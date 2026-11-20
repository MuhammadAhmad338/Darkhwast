import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/app_settings.dart';
import '../../theme.dart';

/// Three swipeable pages explaining how the app works.
/// Shown after Get Started, and again from the home screen's help button.
class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key, required this.onFinish, this.onBack});

  final VoidCallback onFinish;

  /// If set, a back arrow is shown (used during first launch).
  final VoidCallback? onBack;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final slides = [
      _Slide(Icons.grid_view_rounded, s.overview1Title, s.overview1Body,
          const [Icons.event_busy, Icons.school, Icons.gavel]),
      _Slide(Icons.edit_note_rounded, s.overview2Title, s.overview2Body,
          const [Icons.person, Icons.badge, Icons.calendar_month]),
      _Slide(Icons.ios_share_rounded, s.overview3Title, s.overview3Body,
          const [Icons.chat, Icons.print, Icons.picture_as_pdf]),
    ];
    final isLast = _index == slides.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: back arrow and Skip.
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  if (widget.onBack != null)
                    IconButton(icon: const BackButtonIcon(), onPressed: widget.onBack)
                  else
                    const SizedBox(width: 48),
                  const Spacer(),
                  if (!isLast)
                    TextButton(
                      onPressed: widget.onFinish,
                      child: Text(s.skip, style: const TextStyle(fontSize: 17)),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                children: [for (final slide in slides) _SlideView(slide: slide)],
              ),
            ),
            // Dots.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 28 : 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: i == _index ? brandColor : const Color(0xFFD6DCE8),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (isLast) {
                      widget.onFinish();
                    } else {
                      _pages.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                    }
                  },
                  child: Text(isLast ? s.startWriting : s.next),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide {
  const _Slide(this.icon, this.title, this.body, this.smallIcons);
  final IconData icon;
  final String title;
  final String body;
  final List<IconData> smallIcons;
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        children: [
          // Picture: a big circle with the main icon and three small ones.
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(color: colors.primaryContainer.withValues(alpha: 0.45), shape: BoxShape.circle),
                ),
                Container(
                  width: 132,
                  height: 132,
                  decoration: const BoxDecoration(color: brandColor, shape: BoxShape.circle),
                  child: Icon(slide.icon, size: 68, color: Colors.white),
                ),
                for (final (i, icon) in slide.smallIcons.indexed)
                  Align(
                    alignment: const [Alignment(-0.85, -0.7), Alignment(0.9, -0.35), Alignment(-0.55, 0.9)][i],
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 3))],
                      ),
                      child: Icon(icon, color: brandColor, size: 26),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text(slide.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text(
            slide.body,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, color: colors.onSurfaceVariant, height: 1.5),
          ),
        ],
      ),
    );
  }
}
