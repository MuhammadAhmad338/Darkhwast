import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/app_settings.dart';
import '../theme.dart';
import '../widgets/app_logo.dart';

/// One official website shown on the About screen.
class OfficialLink {
  const OfficialLink({required this.en, required this.ur, required this.url});

  final String en;
  final String ur;
  final String url;
}

/// Official websites. To add or change one, edit this list.
/// Check each link opens the right site before releasing.
const officialLinks = [
  OfficialLink(en: 'NADRA (CNIC, B-Form)', ur: 'نادرا (شناختی کارڈ، ب فارم)', url: 'https://www.nadra.gov.pk'),
  OfficialLink(en: 'Pakistan Citizen\'s Portal (complaints)', ur: 'پاکستان سٹیزن پورٹل (شکایات)', url: 'https://citizenportal.gov.pk'),
  OfficialLink(en: 'Punjab Police', ur: 'پنجاب پولیس', url: 'https://punjabpolice.gov.pk'),
  OfficialLink(en: 'State Bank of Pakistan', ur: 'سٹیٹ بینک آف پاکستان', url: 'https://www.sbp.org.pk'),
];

/// App info, the full disclaimer, and links to official websites.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _open(BuildContext context, String url, String errorText) async {
    final messenger = ScaffoldMessenger.of(context);
    bool ok;
    try {
      ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } on PlatformException {
      ok = false;
    }
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(errorText)));
  }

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
          const SizedBox(height: 16),

          // Official websites.
          Card(
            elevation: 0,
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(s.officialLinks, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(s.officialLinksHelp, style: textTheme.bodySmall),
                ),
                for (final link in officialLinks)
                  ListTile(
                    leading: const Icon(Icons.public, color: brandColor),
                    title: Text(s.isUrdu ? link.ur : link.en),
                    subtitle: Text(
                      link.url.replaceFirst('https://', ''),
                      textDirection: TextDirection.ltr,
                    ),
                    trailing: const Icon(Icons.open_in_new, size: 20),
                    onTap: () => _open(context, link.url, s.linkOpenError),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
