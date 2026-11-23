import 'dart:io';

import 'package:darkhwast/app.dart';
import 'package:darkhwast/main.dart';
import 'package:darkhwast/models/letter_template.dart';
import 'package:darkhwast/providers/branding_store.dart';
import 'package:darkhwast/providers/pro_store.dart';
import 'package:darkhwast/providers/template_store.dart';
import 'package:darkhwast/screens/preview_screen.dart';
import 'package:darkhwast/services/letter_builder.dart';
import 'package:darkhwast/services/pro_backend.dart';
import 'package:darkhwast/services/share_service.dart';
import 'package:darkhwast/services/template_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _letter = BuiltLetter(language: 'en', blocks: [BuiltBlock(type: BlockType.text, text: 'Dear Sir')]);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
  });

  group('shared text', () {
    test('free users get the "Made with Letter Writer" line, in the letter language', () {
      expect(ShareService.composeText(_letter, isPro: false), 'Dear Sir\n\n— Made with Letter Writer app');
      const urdu = BuiltLetter(language: 'ur', blocks: [BuiltBlock(type: BlockType.text, text: 'جنابِ عالی')]);
      expect(ShareService.composeText(urdu, isPro: false), endsWith('لیٹر رائٹر ایپ سے تیار کردہ'));
    });

    test('Pro users get no line, and their letterhead on top', () {
      expect(ShareService.composeText(_letter, isPro: true), 'Dear Sir');
      const head = Letterhead(title: 'Ahmed Photostat', lines: ['Main Bazaar', '']);
      expect(ShareService.composeText(_letter, isPro: true, letterhead: head), 'Ahmed Photostat\nMain Bazaar\n\nDear Sir');
    });
  });

  group('ProStore', () {
    late SharedPreferences prefs;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('buying turns Pro on and remembers it for next start', () async {
      final store = ProStore(FakeProBackend(), prefs);
      await store.init();
      expect(store.isPro, isFalse);
      await store.loadPlans();
      expect(store.plans.map((p) => p.isYearly), [false, true]);

      expect(await store.buy(store.plans.first), PurchaseOutcome.success);
      expect(store.isPro, isTrue);
      expect(ProStore(UnavailableBackend(), prefs).isPro, isTrue, reason: 'cached for offline start');
    });

    test('cancelling keeps Pro off', () async {
      final store = ProStore(FakeProBackend(outcome: PurchaseOutcome.cancelled), prefs);
      await store.loadPlans();
      expect(await store.buy(store.plans.first), PurchaseOutcome.cancelled);
      expect(store.isPro, isFalse);
    });

    test('restore finds an existing subscription', () async {
      final store = ProStore(FakeProBackend(pro: true), prefs);
      expect(await store.restore(), isTrue);
      expect(store.isPro, isTrue);
    });

    test('without a RevenueCat key nothing can be bought', () async {
      final store = ProStore(UnavailableBackend(), prefs);
      await store.init();
      await store.loadPlans();
      expect(store.isAvailable, isFalse);
      expect(store.plans, isEmpty);
    });
  });

  test('BrandingStore saves the letterhead and the signature picture', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final dir = Directory.systemTemp.createTempSync('branding_test');
    final store = BrandingStore(prefs, dir);
    await store.saveLetterhead(const Letterhead(title: 'Ali', lines: ['Lahore']), on: true);
    await store.saveSignature(Uint8List.fromList([1, 2, 3]));

    final again = BrandingStore(prefs, dir);
    await again.load();
    expect(again.letterhead.title, 'Ali');
    expect(again.letterhead.lines, ['Lahore']);
    expect(again.signature, [1, 2, 3]);
  });

  testWidgets('free user: Signature opens the paywall; after subscribing it opens the settings', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'app_language': 'en', 'onboarding_done': true});
    final prefs = await SharedPreferences.getInstance();
    final library = (await tester.runAsync(() => TemplateService(rootBundle).load()))!;
    final template = library.templates['leave_sick_student']!;

    await tester.pumpWidget(AppProviders(
      prefs: prefs,
      templates: TemplateStore.loaded(library),
      pro: ProStore(FakeProBackend(), prefs),
      branding: BrandingStore(prefs, Directory.systemTemp.createTempSync('darkhwast_test')),
      child: const DarkhwastApp(),
    ));
    await tester.pumpAndSettle();

    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => PreviewScreen(
          template: template,
          values: const {'name': 'Ali', 'class': '8', 'school': 'GHS', 'city': 'Lahore', 'illness': 'fever',
            'from_date': '2026-11-20', 'to_date': '2026-11-21', 'recipient': 'principal', 'gender': 'boy'},
          language: 'en',
        )));
    await tester.pumpAndSettle();
    // The Pro buttons are under the letter: scroll down to them.
    await tester.scrollUntilVisible(find.textContaining('Made with Letter Writer'), 300);
    expect(find.text('PRO'), findsNWidgets(2));
    expect(find.textContaining('Made with Letter Writer'), findsOneWidget);

    await tester.tap(find.text('Signature'));
    await tester.pumpAndSettle();
    expect(find.text('Letter Writer Pro'), findsOneWidget);
    expect(find.text('Save 50%'), findsOneWidget); // $29.99/year vs $4.99 × 12.

    await tester.tap(find.text('Subscribe'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Pro!'), findsOneWidget);
    expect(find.text('PRO'), findsNothing);
    expect(find.textContaining('Made with Letter Writer'), findsNothing);

    await tester.pump(const Duration(seconds: 5)); // Let the "Welcome" message go away.
    await tester.pumpAndSettle();
    await tester.tap(find.text('Signature'));
    await tester.pumpAndSettle();
    expect(find.text('Signature & Letterhead'), findsOneWidget);
  });
}
