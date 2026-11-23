import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/app_settings.dart';
import '../../theme.dart';
import '../../widgets/app_logo.dart';

/// First screen on first launch: logo, language choice, and "Get Started".
class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final chosen = context.watch<AppSettings>().lang;

    return Scaffold(
      backgroundColor: brandColor,
      body: Column(
        children: [
          // Green top: logo and name.
          Expanded(
            child: SafeArea(
              bottom: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppLogo(size: 104),
                      const SizedBox(height: 20),
                      const Text(
                        'Letter Writer',
                        style: TextStyle(
                          fontFamily: latinFont,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'لیٹر رائٹر',
                        style: TextStyle(fontFamily: urduFont, fontSize: 28, color: Colors.white, height: 1.8),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.tagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 17, color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // White bottom sheet: language + button.
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Shown in both languages, since the user may only read one.
                  const Text(
                    'Choose your language',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: latinFont, fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  const Text(
                    'اپنی زبان منتخب کریں',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: urduFont, fontSize: 17, height: 1.9),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: LanguageCard(
                          label: 'English',
                          sample: 'Aa',
                          font: latinFont,
                          selected: chosen == 'en',
                          onTap: () => context.read<AppSettings>().setLanguage('en'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LanguageCard(
                          label: 'اردو',
                          sample: 'اب',
                          font: urduFont,
                          selected: chosen == 'ur',
                          onTap: () => context.read<AppSettings>().setLanguage('ur'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () async {
                      // Save English if the user didn't tap a language.
                      if (context.read<AppSettings>().language == null) {
                        await context.read<AppSettings>().setLanguage('en');
                      }
                      onGetStarted();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(s.getStarted),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A big tappable card for one language, with a green border when chosen.
class LanguageCard extends StatelessWidget {
  const LanguageCard({
    super.key,
    required this.label,
    required this.sample,
    required this.font,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String sample;
  final String font;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colors.primaryContainer.withValues(alpha: 0.5) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: selected ? brandColor : colors.outlineVariant, width: selected ? 2.5 : 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 112,
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(sample, style: TextStyle(fontFamily: font, fontSize: 26, color: brandColor, height: 1.3)),
                    Text(label, style: TextStyle(fontFamily: font, fontSize: 20, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (selected)
                const PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: Icon(Icons.check_circle, color: brandColor, size: 24),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
