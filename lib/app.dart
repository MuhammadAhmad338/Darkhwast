import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import 'providers/app_settings.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding/onboarding_flow.dart';
import 'theme.dart';

class DarkhwastApp extends StatelessWidget {
  const DarkhwastApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final lang = settings.lang;
    final onboardingDone = settings.onboardingDone;

    return MaterialApp(
      title: 'Letter Writer',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(lang),
      // Setting the locale to Urdu makes the whole app right-to-left, and
      // these delegates translate built-in widgets (date picker, etc.).
      locale: Locale(lang),
      supportedLocales: const [Locale('en'), Locale('ur')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: onboardingDone ? const HomeScreen() : const OnboardingFlow(),
    );
  }
}
