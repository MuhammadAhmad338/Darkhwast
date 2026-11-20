import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../providers/app_settings.dart';
import '../providers/template_store.dart';
import '../theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/category_tile.dart';
import 'language_select_screen.dart';
import 'letter_list_screen.dart';
import 'onboarding/overview_screen.dart';
import 'pro/paywall_screen.dart';

/// Green header + grid of letter categories.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final store = context.watch<TemplateStore>();
    final lib = store.library;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(strings: s)),
          if (store.isLoading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
          else if (lib == null)
            SliverFillRemaining(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('${s.loadError}\n\n${store.error}', textAlign: TextAlign.center),
                ),
              ),
            )
          else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Text(s.categories, style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverGrid.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: s.isUrdu ? 0.82 : 0.9,
                  children: [
                    for (final category in lib.categories)
                      CategoryTile(
                        icon: categoryIcon(category.icon),
                        color: categoryColor(category.icon),
                        title: category.title.get(s.lang),
                        subtitle: category.letterIds.isEmpty ? s.soon : s.letterCount(category.letterIds.length),
                        dimmed: category.letterIds.isEmpty,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => LetterListScreen(category: category)),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [brandColor, brandColorDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 8, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppLogo(size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.appName,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.workspace_premium, color: Color(0xFFFFD54F)),
                    tooltip: s.pro,
                    onPressed: () => openProFeature(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.help_outline, color: Colors.white),
                    tooltip: s.help,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => OverviewScreen(onFinish: () => Navigator.of(context).pop()),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.translate, color: Colors.white),
                    tooltip: s.language,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const LanguageSelectScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Text(
                  s.homeQuestion,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(icon: Icons.wifi_off, label: s.offline),
                  const _Chip(icon: Icons.translate, label: 'English · اردو'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

/// Icon names used in index.json → icons. Add a line here for a new icon.
IconData categoryIcon(String name) => switch (name) {
      'leave' => Icons.event_busy,
      'school' => Icons.school,
      'complaint' => Icons.report_problem,
      'affidavit' => Icons.gavel,
      'noc' => Icons.verified,
      'bank' => Icons.account_balance,
      'police' => Icons.local_police,
      _ => Icons.description,
    };

/// Each category gets its own colour so people can find it again quickly.
Color categoryColor(String name) => switch (name) {
      'leave' => const Color(0xFF0E7C86),
      'school' => const Color(0xFFC2185B),
      'complaint' => const Color(0xFFE0701B),
      'affidavit' => const Color(0xFF8B5E34),
      'noc' => const Color(0xFF2E7D32),
      'bank' => const Color(0xFF5E35B1),
      'police' => const Color(0xFF37474F),
      _ => brandColor,
    };
