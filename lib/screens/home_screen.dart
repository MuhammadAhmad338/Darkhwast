import 'package:material_ui/material_ui.dart';
import '../providers/template_store.dart';
import 'onboarding/overview_screen.dart';
import 'package:provider/provider.dart';
import '../models/letter_template.dart';
import '../providers/app_settings.dart';
import '../widgets/category_tile.dart';
import 'language_select_screen.dart';
import '../l10n/app_strings.dart';
import '../widgets/app_logo.dart';
import 'letter_form_screen.dart';
import 'letter_list_screen.dart';
import 'pro/paywall_screen.dart';
import '../widgets/motion.dart';
import 'search_screen.dart';
import 'about_screen.dart';
import '../theme.dart';

/// Blue header with search, "Popular letters", and the grid of categories.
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
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (lib == null)
            SliverFillRemaining(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    '${s.loadError}\n\n${store.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else ...[
            if (lib.popular.isNotEmpty) ...[
              _SectionTitle(
                text: s.popular,
                icon: Icons.local_fire_department,
                iconColor: const Color(0xFFF4511E),
              ),
              SliverToBoxAdapter(
                child: _PopularRow(library: lib, strings: s),
              ),
            ],
            _SectionTitle(
              text: s.categories,
              icon: Icons.apps_rounded,
              iconColor: brandColor
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: s.isUrdu ? 0.86 : 0.95,
                children: [
                  for (final (i, category) in lib.categories.indexed)
                    FadeSlideIn(
                      index: i + 2,
                      child: CategoryTile(
                        heroTag: categoryHeroTag(category),
                        icon: categoryIcon(category.icon),
                        color: categoryColor(category.icon),
                        title: category.title.get(s.lang),
                        subtitle: category.letterIds.isEmpty
                            ? s.soon
                            : s.letterCount(category.letterIds.length),
                        dimmed: category.letterIds.isEmpty,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                LetterListScreen(category: category),
                          ),
                        ),
                      ),
                    ),
                ]
              )
            )
          ],
          // Small disclaimer line at the very bottom of the home screen.
          SliverSafeArea(
            top: false,
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Text(
                  s.notAffiliated,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.text,
    required this.icon,
    required this.iconColor,
  });

  final String text;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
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
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A5FBF), brandColor, brandColorDark],
          ),
        ),
        child: Stack(
          children: [
            // Soft circles in the background, just for looks.
            const PositionedDirectional(
              top: -60,
              end: -40,
              child: _Bubble(size: 200, opacity: 0.08),
            ),
            const PositionedDirectional(
              top: 90,
              end: 70,
              child: _Bubble(size: 70, opacity: 0.07),
            ),
            const PositionedDirectional(
              bottom: -50,
              start: -30,
              child: _Bubble(size: 150, opacity: 0.06),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 8, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppLogo(size: 42),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s.appName,
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        _HeaderButton(
                          icon: Icons.workspace_premium,
                          color: const Color(0xFFFFD54F),
                          tooltip: s.pro,
                          onTap: () => openProFeature(context),
                        ),
                        _HeaderButton(
                          icon: Icons.help_outline,
                          tooltip: s.help,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => OverviewScreen(
                                onFinish: () => Navigator.of(context).pop(),
                              ),
                            ),
                          ),
                        ),
                        _HeaderButton(
                          icon: Icons.info_outline,
                          tooltip: s.about,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AboutScreen(),
                            ),
                          ),
                        ),
                        _HeaderButton(
                          icon: Icons.translate,
                          tooltip: s.language,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const LanguageSelectScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.greeting(DateTime.now())} 👋',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          // Nastaliq letters are tall, so Urdu needs more room between lines.
                          SizedBox(height: s.isUrdu ? 16 : 2),
                          Text(
                            s.homeQuestion,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SearchBar(hint: s.searchHint),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _Chip(icon: Icons.wifi_off, label: s.offline),
                              const _Chip(
                                icon: Icons.translate,
                                label: 'English · اردو',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White round icon button on the blue header.
class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = Colors.white,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: Tooltip(
        message: tooltip,
        child: Pressable(
          onTap: onTap,
          scale: 0.88,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
        ),
      ),
    );
  }
}

/// Looks like a search box; tapping it opens the search screen.
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.hint});

  final String hint;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.98,
      onTap: () => Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 250),
          pageBuilder: (_, _, _) => const SearchScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      child: Hero(
        tag: 'search-bar',
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          elevation: 3,
          shadowColor: Colors.black26,
          child: SizedBox(
            height: 54,
            child: Row(
              children: [
                const SizedBox(width: 14),
                const Icon(Icons.search, color: brandColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: opacity),
      shape: BoxShape.circle,
    ),
  );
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
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Side-scrolling cards for the most-used letters: one tap to the form.
class _PopularRow extends StatelessWidget {
  const _PopularRow({required this.library, required this.strings});

  final TemplateLibrary library;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final letters = library.popular;
    return SizedBox(
      height: strings.isUrdu ? 156 : 128,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: letters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final letter = letters[i];
          final category = library.categoryOf(letter.id);
          final color = categoryColor(category?.icon ?? '');
          return FadeSlideIn(
            index: i,
            child: Pressable(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LetterFormScreen(template: letter),
                ),
              ),
              child: Container(
                width: 158,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color, Color.lerp(color, Colors.black, 0.25)!],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    PositionedDirectional(
                      end: -14,
                      bottom: -14,
                      child: Icon(
                        categoryIcon(category?.icon ?? ''),
                        size: 70,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            categoryIcon(category?.icon ?? ''),
                            size: 19,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          letter.title.get(strings.lang),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: strings.isUrdu ? 14 : 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        // Room for Nastaliq's low strokes, which hang below the line.
                        if (strings.isUrdu) const SizedBox(height: 6),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Shared by the home tile and the category screen, so the icon "flies" across.
String categoryHeroTag(LetterCategory category) =>
    'category-icon-${category.id}';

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
