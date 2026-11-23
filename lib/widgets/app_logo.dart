import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The Letter Writer logo: a white rounded tile with a green letter-and-pen icon.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: size * 0.2, offset: Offset(0, size * 0.06)),
        ],
      ),
      child: Icon(Icons.edit_document, size: size * 0.58, color: brandColor),
    );
  }
}
