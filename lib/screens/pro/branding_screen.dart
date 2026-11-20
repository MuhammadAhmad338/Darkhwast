import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../providers/app_settings.dart';
import '../../providers/branding_store.dart';
import 'signature_pad_screen.dart';

/// Pro: set up the letterhead and signature that appear on every letter.
class BrandingScreen extends StatefulWidget {
  const BrandingScreen({super.key});

  @override
  State<BrandingScreen> createState() => _BrandingScreenState();
}

class _BrandingScreenState extends State<BrandingScreen> {
  late final TextEditingController _title;
  late final TextEditingController _lines;
  late bool _letterheadOn;

  @override
  void initState() {
    super.initState();
    final store = context.read<BrandingStore>();
    _title = TextEditingController(text: store.letterhead.title);
    _lines = TextEditingController(text: store.letterhead.lines.join('\n'));
    _letterheadOn = store.letterheadOn;
  }

  @override
  void dispose() {
    _title.dispose();
    _lines.dispose();
    super.dispose();
  }

  Future<void> _saveLetterhead(AppStrings s) async {
    FocusScope.of(context).unfocus();
    await context.read<BrandingStore>().saveLetterhead(
          Letterhead(title: _title.text, lines: _lines.text.split('\n').where((l) => l.trim().isNotEmpty).toList()),
          on: _letterheadOn,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(s.saved)));
  }

  Future<void> _drawSignature() async {
    final png = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(builder: (_) => const SignaturePadScreen()),
    );
    if (png != null && mounted) await context.read<BrandingStore>().saveSignature(png);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final store = context.watch<BrandingStore>();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: Text(s.signatureAndLetterhead)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          // ---- Letterhead ----
          _Section(
            icon: Icons.badge,
            title: s.letterhead,
            help: s.letterheadHelp,
            trailing: Switch(value: _letterheadOn, onChanged: (v) => setState(() => _letterheadOn = v)),
            children: [
              Text(s.letterheadTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(controller: _title, decoration: const InputDecoration(hintText: 'Ali Ahmed / Ahmed Photostat')),
              const SizedBox(height: 14),
              Text(s.letterheadLines, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _lines,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(hintText: 'Shop 4, Main Bazaar, Lahore\n0300-1234567'),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(onPressed: () => _saveLetterhead(s), icon: const Icon(Icons.save), label: Text(s.save)),
            ],
          ),
          const SizedBox(height: 16),

          // ---- Signature ----
          _Section(
            icon: Icons.draw,
            title: s.signature,
            help: s.signatureHelp,
            trailing: store.signature == null
                ? null
                : Switch(value: store.signatureOn, onChanged: (v) => store.setSignatureOn(v)),
            children: [
              if (store.signature != null) ...[
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Image.memory(store.signature!, fit: BoxFit.contain),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(onPressed: _drawSignature, icon: const Icon(Icons.edit), label: Text(s.redraw)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => store.deleteSignature(),
                        icon: const Icon(Icons.delete_outline),
                        label: Text(s.delete),
                      ),
                    ),
                  ],
                ),
              ] else
                FilledButton.icon(onPressed: _drawSignature, icon: const Icon(Icons.draw), label: Text(s.drawSignature)),
            ],
          ),
          const SizedBox(height: 12),
          Text(s.youArePro, textAlign: TextAlign.center, style: TextStyle(color: muted)),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.help, required this.children, this.trailing});

  final IconData icon;
  final String title;
  final String help;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
                ?trailing,
              ],
            ),
            const SizedBox(height: 4),
            Text(help, style: TextStyle(color: colors.onSurfaceVariant)),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}
