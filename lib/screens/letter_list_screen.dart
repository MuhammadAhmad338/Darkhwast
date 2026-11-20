import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../models/letter_template.dart';
import '../providers/app_settings.dart';
import '../providers/template_store.dart';
import '../widgets/letter_card.dart';
import '../widgets/motion.dart';
import 'home_screen.dart';
import 'letter_form_screen.dart';

/// The letters inside one category, under a coloured banner.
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
    final dark = Color.lerp(color, Colors.black, 0.3)!;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            backgroundColor: color,
            foregroundColor: Colors.white,
            title: Text(category.title.get(lang), style: const TextStyle(color: Colors.white)),
            flexibleSpace: FlexibleSpaceBar(
              background: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color, dark]),
                ),
                child: Stack(
                  children: [
                    PositionedDirectional(
                      end: -30,
                      bottom: -30,
                      child: Icon(icon, size: 170, color: Colors.white.withValues(alpha: 0.10)),
                    ),
                    PositionedDirectional(
                      start: 20,
                      bottom: 22,
                      child: Row(
                        children: [
                          Hero(
                            tag: categoryHeroTag(category),
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(icon, size: 32, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            s.letterCount(letters.length),
                            style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (letters.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(s.comingSoon, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: muted)),
                ),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              sliver: SliverToBoxAdapter(
                child: Text(s.chooseLetter, style: TextStyle(fontSize: 16, color: muted, fontWeight: FontWeight.w500)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverList.separated(
                itemCount: letters.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final letter = letters[i];
                  return FadeSlideIn(
                    index: i,
                    child: LetterCard(
                      title: letter.title.get(lang),
                      subtitle: s.questionCount(letter.fields.length),
                      color: color,
                      icon: Icons.description_outlined,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => LetterFormScreen(template: letter)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
