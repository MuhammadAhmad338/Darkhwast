import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../models/letter_template.dart';
import '../providers/app_settings.dart';
import '../providers/template_store.dart';
import 'home_screen.dart';
import 'letter_form_screen.dart';

/// The letters inside one category.
class LetterListScreen extends StatelessWidget {
  const LetterListScreen({super.key, required this.category});

  final LetterCategory category;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final lang = s.lang;
    final letters = context.watch<TemplateStore>().library?.lettersIn(category) ?? const [];
    final color = categoryColor(category.icon);
    final icon = categoryIcon(category.icon);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: Text(category.title.get(lang))),
      body: letters.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
                      child: Icon(icon, size: 48, color: color),
                    ),
                    const SizedBox(height: 20),
                    Text(s.soon, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(s.comingSoon, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: muted)),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                  child: Text(s.chooseLetter, style: TextStyle(fontSize: 16, color: muted)),
                ),
                for (final letter in letters)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => LetterFormScreen(template: letter)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(Icons.description_outlined, color: color, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  letter.title.get(lang),
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                ),
                              ),
                              Icon(Icons.chevron_right, color: muted),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
