import 'package:material_ui/material_ui.dart';
import '../providers/app_settings.dart';
import 'package:provider/provider.dart';
import '../widgets/app_logo.dart';
import '../theme.dart';

/// App info and the full disclaimer.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(s.about)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Logo, name and tagline.
          Column(
            children: [
              const AppLogo(size: 72),
              const SizedBox(height: 12),
              Text(s.appName, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(s.tagline, textAlign: TextAlign.center, style: textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 24),

          // Full disclaimer.
          Card(
            elevation: 0,
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, color: brandColor),
                      const SizedBox(width: 8),
                      Text(s.disclaimerTitle, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(s.disclaimerBody, style: textTheme.bodyMedium?.copyWith(height: s.isUrdu ? 2.0 : 1.5)),
                ],
              ),
            ),
          ),
        ]
      )
    );
  }
}
