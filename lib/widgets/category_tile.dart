import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// A big square button on the home screen, tinted with its category colour.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.heroTag,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.dimmed = false,
  });

  final Object heroTag;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Shown faded when the category has no letters yet.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Pressable(
      onTap: onTap,
      child: Opacity(
        opacity: dimmed ? 0.6 : 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: Colors.white,
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [color.withValues(alpha: 0.13), Colors.white, Colors.white],
              stops: const [0, 0.55, 1],
            ),
            border: Border.all(color: color.withValues(alpha: 0.18)),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.10), blurRadius: 14, offset: const Offset(0, 6))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Big faded icon in the corner, for decoration.
              PositionedDirectional(
                end: -18,
                bottom: -18,
                child: Icon(icon, size: 92, color: color.withValues(alpha: 0.07)),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Hero(
                          tag: heroTag,
                          child: Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [color, Color.lerp(color, Colors.black, 0.2)!],
                              ),
                              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 4))],
                            ),
                            child: Icon(icon, size: 28, color: Colors.white),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.10), shape: BoxShape.circle),
                          child: Icon(Icons.arrow_forward_rounded, size: 16, color: color),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Flexible: long titles or big phone fonts shrink to "…" instead of overflowing.
                    Flexible(
                      flex: 4,
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, color: muted, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
