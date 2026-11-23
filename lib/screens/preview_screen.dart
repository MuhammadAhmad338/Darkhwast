import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../models/letter_template.dart';
import '../l10n/app_strings.dart';
import '../providers/app_settings.dart';
import '../providers/branding_store.dart';
import '../providers/pro_store.dart';
import '../services/letter_builder.dart';
import '../services/share_service.dart';
import '../widgets/letter_view.dart';
import '../widgets/motion.dart';
import 'pro/paywall_screen.dart';

/// Shows the finished letter with Copy / WhatsApp / Edit buttons.
class PreviewScreen extends StatelessWidget {
  const PreviewScreen({
    super.key,
    required this.template,
    required this.values,
    required this.language,
  });

  final LetterTemplate template;
  final Map<String, String> values;
  final String language;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final letter = LetterBuilder(template: template, values: values, language: language).build();
    final isPro = context.watch<ProStore>().isPro;
    final branding = context.watch<BrandingStore>();

    // Pro extras, only when Pro is active and the user switched them on.
    final letterhead = isPro && branding.letterheadOn && !branding.letterhead.isEmpty ? branding.letterhead : null;
    final signature = isPro && branding.signatureOn ? branding.signature : null;
    final shareText = ShareService.composeText(letter, isPro: isPro, letterhead: letterhead);

    void toast(String message) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    return Scaffold(
      appBar: AppBar(title: Text(s.yourLetter)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FadeSlideIn(child: _ReadyBanner(text: s.letterReady)),
          const SizedBox(height: 12),
          // The letter "page" slides up into view.
          FadeSlideIn(
            index: 1,
            offset: 60,
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(color: Color(0x1A000000), blurRadius: 24, offset: Offset(0, 10)),
                  BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1)),
                ],
              ),
              child: LetterView(letter: letter, letterhead: letterhead, signature: signature),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(index: 3, child: _ProExtras(strings: s, isPro: isPro)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.chat,
                  label: s.whatsapp,
                  filled: true,
                  onPressed: () async {
                    final ok = await ShareService.sendToWhatsApp(shareText);
                    if (!ok) toast(s.noWhatsapp);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  icon: Icons.copy,
                  label: s.copy,
                  onPressed: () async {
                    await ShareService.copyText(shareText);
                    toast(s.copied);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  icon: Icons.edit,
                  label: s.edit,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Green "Your letter is ready" strip with a tick that pops in.
class _ReadyBanner extends StatelessWidget {
  const _ReadyBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF2E7D32);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: green.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.elasticOut,
            builder: (context, v, child) => Transform.scale(scale: v, child: child),
            child: const Icon(Icons.check_circle, color: green, size: 26),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: green)),
          ),
        ],
      ),
    );
  }
}

/// Under the letter: "Signature" and "Letterhead" buttons, and for free users
/// a note that shared letters carry a "Made with Letter Writer" line.
class _ProExtras extends StatelessWidget {
  const _ProExtras({required this.strings, required this.isPro});

  final AppStrings strings;
  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    Widget button(IconData icon, String label) => Expanded(
          child: OutlinedButton(
            onPressed: () => openProFeature(context),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52), padding: const EdgeInsets.symmetric(horizontal: 8)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 6),
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15))),
                if (!isPro) ...[const SizedBox(width: 6), _ProBadge(text: s.proBadge)],
              ],
            ),
          ),
        );

    return Column(
      children: [
        Row(
          children: [
            button(Icons.draw, s.signature),
            const SizedBox(width: 8),
            button(Icons.badge, s.letterhead),
          ],
        ),
        if (!isPro)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(child: Text(s.footerNote, style: TextStyle(fontSize: 13, color: muted))),
                TextButton(onPressed: () => openProFeature(context), child: Text(s.remove)),
              ],
            ),
          ),
      ],
    );
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(color: const Color(0xFFFFC107), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF3E2C00))),
    );
  }
}

/// Icon on top, word underneath, so it fits on small screens.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 26),
          const SizedBox(height: 2),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
    final style = ButtonStyle(
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
      minimumSize: const WidgetStatePropertyAll(Size(0, 72)),
    );
    return filled
        ? FilledButton(onPressed: onPressed, style: style, child: child)
        : OutlinedButton(onPressed: onPressed, style: style, child: child);
  }
}
