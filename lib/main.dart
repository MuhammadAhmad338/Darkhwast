import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/app_settings.dart';
import 'providers/branding_store.dart';
import 'providers/pro_store.dart';
import 'providers/template_store.dart';
import 'services/pro_backend.dart';
import 'services/profile_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load phone storage and month names (English + Urdu) before the app starts.
  final prefs = await SharedPreferences.getInstance();
  await initializeDateFormatting('en');
  await initializeDateFormatting('ur');

  runApp(
    AppProviders(
      prefs: prefs,
      templates: TemplateStore()..load(rootBundle),
      // Pro status is checked in the background; the app doesn't wait for it.
      pro: ProStore(ProBackend.create(), prefs)..init(),
      branding: BrandingStore(prefs)..load(),
      child: const DarkhwastApp(),
    ),
  );
}

/// Puts the shared app objects above every screen, so any screen can use
/// `context.watch<AppSettings>()`, `context.watch<ProStore>()` or
/// `context.read<ProfileRepository>()`.
class AppProviders extends StatelessWidget {
  const AppProviders({
    super.key,
    required this.prefs,
    required this.templates,
    required this.pro,
    required this.branding,
    required this.child,
  });

  final SharedPreferences prefs;
  final TemplateStore templates;
  final ProStore pro;
  final BrandingStore branding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppSettings(prefs)),
        ChangeNotifierProvider.value(value: templates),
        ChangeNotifierProvider.value(value: pro),
        ChangeNotifierProvider.value(value: branding),
        Provider(create: (_) => ProfileRepository(prefs)),
      ],
      child: child,
    );
  }
}
