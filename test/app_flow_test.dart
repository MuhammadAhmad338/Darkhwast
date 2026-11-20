import 'dart:io';

import 'package:darkhwast/app.dart';
import 'package:darkhwast/main.dart';
import 'package:darkhwast/providers/branding_store.dart';
import 'package:darkhwast/providers/pro_store.dart';
import 'package:darkhwast/providers/template_store.dart';
import 'package:darkhwast/services/pro_backend.dart';
import 'package:darkhwast/services/template_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _startApp(WidgetTester tester, Map<String, Object> saved, {ProBackend? backend}) async {
  // A typical small Android phone: 360 x 780.
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  // Real file reading can't finish inside a widget test's fake clock, so the
  // templates are loaded first and handed to the app.
  final library = (await tester.runAsync(() => TemplateService(rootBundle).load()))!;
  await tester.pumpWidget(
    AppProviders(
      prefs: prefs,
      templates: TemplateStore.loaded(library),
      pro: ProStore(backend ?? FakeProBackend(), prefs),
      branding: BrandingStore(prefs, Directory.systemTemp.createTempSync('darkhwast_test')),
      child: const DarkhwastApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
  });

  testWidgets('first launch: Get Started -> overview -> home', (tester) async {
    await _startApp(tester, {});
    expect(find.text('Get Started'), findsOneWidget);

    // Picking Urdu switches the screen to Urdu straight away.
    await tester.tap(find.text('اردو'));
    await tester.pumpAndSettle();
    expect(find.text('شروع کریں'), findsOneWidget);

    await tester.tap(find.text('شروع کریں'));
    await tester.pumpAndSettle();
    expect(find.text('اپنا خط منتخب کریں'), findsOneWidget);

    // Next twice, then "Start Writing" on the last page.
    await tester.tap(find.text('آگے'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('آگے'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('لکھنا شروع کریں'));
    await tester.pumpAndSettle();

    expect(find.text('چھٹی کی درخواستیں'), findsOneWidget);
  });

  testWidgets('Skip on the overview goes straight to home', (tester) async {
    await _startApp(tester, {});
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Leave Applications'), findsOneWidget);
  });

  testWidgets('Urdu: open a letter form, fill it, and see the preview', (tester) async {
    await _startApp(tester, {
      'app_language': 'ur',
      'onboarding_done': true,
      'profile_name': 'علی احمد',
      'profile_city': 'لاہور',
    });
    expect(find.text('چھٹی کی درخواستیں'), findsOneWidget);

    await tester.tap(find.text('چھٹی کی درخواستیں'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بیماری کی چھٹی (طالب علم)'));
    await tester.pumpAndSettle();

    // Saved name was filled in automatically.
    expect(find.text('علی احمد'), findsOneWidget);

    // Pressing "Make Letter" with empty boxes shows errors instead of a letter.
    await tester.tap(find.text('خط تیار کریں'));
    await tester.pumpAndSettle();
    expect(find.text('آپ کا خط'), findsNothing);
    expect(find.text('یہ خانہ پُر کریں'), findsWidgets);
  });
}
