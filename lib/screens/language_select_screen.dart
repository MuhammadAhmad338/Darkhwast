import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/app_settings.dart';
import '../theme.dart';
import 'onboarding/get_started_screen.dart' show LanguageCard;

/// Change the app language later (from the home screen's language button).
class LanguageSelectScreen extends StatelessWidget {
  const LanguageSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<AppSettings>().lang;

    Future<void> choose(String code) async {
      await context.read<AppSettings>().setLanguage(code);
      if (context.mounted) Navigator.of(context).pop();
    }

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Both languages always shown, since the user may not read the other one.
              const Text(
                'Choose your language',
                style: TextStyle(fontFamily: latinFont, fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const Text(
                'اپنی زبان منتخب کریں',
                style: TextStyle(fontFamily: urduFont, fontSize: 22, height: 1.9),
              ),
              const SizedBox(height: 24),
              LanguageCard(
                label: 'English',
                sample: 'Aa',
                font: latinFont,
                selected: current == 'en',
                onTap: () => choose('en'),
              ),
              const SizedBox(height: 12),
              LanguageCard(
                label: 'اردو',
                sample: 'اب',
                font: urduFont,
                selected: current == 'ur',
                onTap: () => choose('ur'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
