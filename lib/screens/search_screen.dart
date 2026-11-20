import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/letter_template.dart';
import '../providers/app_settings.dart';
import '../providers/template_store.dart';
import '../theme.dart';
import '../widgets/letter_card.dart';
import '../widgets/motion.dart';
import 'home_screen.dart';
import 'letter_form_screen.dart';

/// Type a few letters ("leave", "چھٹی", "CNIC") to find any letter.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final lib = context.watch<TemplateStore>().library;
    final query = _controller.text.trim();
    // Before typing, show the popular letters as suggestions.
    final results = lib == null ? const <LetterTemplate>[] : (query.isEmpty ? lib.popular : lib.search(query));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  const BackButton(),
                  Expanded(
                    child: Hero(
                      tag: 'search-bar',
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        elevation: 2,
                        shadowColor: Colors.black26,
                        child: TextField(
                          controller: _controller,
                          autofocus: true,
                          onChanged: (_) => setState(() {}),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: s.searchHint,
                            prefixIcon: const Icon(Icons.search, color: brandColor),
                            suffixIcon: query.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.close),
                                    onPressed: () => setState(_controller.clear),
                                  ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: brandColor, width: 2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (query.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Row(
                  children: [
                    const Icon(Icons.local_fire_department, color: Color(0xFFF4511E), size: 20),
                    const SizedBox(width: 6),
                    Text(s.popular, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
            Expanded(
              child: results.isEmpty
                  ? _NoResults(text: s.noResults)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final letter = results[i];
                        final category = lib!.categoryOf(letter.id);
                        return FadeSlideIn(
                          key: ValueKey('${letter.id}-$query'),
                          index: i,
                          offset: 12,
                          child: LetterCard(
                            title: letter.title.get(s.lang),
                            subtitle: category?.title.get(s.lang) ?? '',
                            color: categoryColor(category?.icon ?? ''),
                            icon: categoryIcon(category?.icon ?? ''),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => LetterFormScreen(template: letter)),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: muted.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: muted)),
          ],
        ),
      ),
    );
  }
}
