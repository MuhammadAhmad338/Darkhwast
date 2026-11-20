import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_settings.dart';

/// Draw a signature with a finger. Returns the signature as a PNG picture.
class SignaturePadScreen extends StatefulWidget {
  const SignaturePadScreen({super.key});

  @override
  State<SignaturePadScreen> createState() => _SignaturePadScreenState();
}

class _SignaturePadScreenState extends State<SignaturePadScreen> {
  /// Each stroke is the list of points from finger-down to finger-up.
  final _strokes = <List<Offset>>[];

  static const _inkWidth = 3.2;

  Future<void> _save() async {
    if (_strokes.isEmpty) return;
    final png = await _exportPng();
    if (mounted) Navigator.of(context).pop(png);
  }

  /// Draws the strokes onto a transparent picture, cropped to the ink.
  Future<Uint8List> _exportPng() async {
    final points = _strokes.expand((s) => s);
    var bounds = Rect.fromPoints(points.first, points.first);
    for (final p in points) {
      bounds = bounds.expandToInclude(Rect.fromCircle(center: p, radius: _inkWidth));
    }
    bounds = bounds.inflate(8);

    const scale = 3.0; // Sharp enough for printing.
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(scale)
      ..translate(-bounds.left, -bounds.top);
    _SignaturePainter.paintStrokes(canvas, _strokes, _inkWidth);
    final image = await recorder
        .endRecording()
        .toImage((bounds.width * scale).ceil(), (bounds.height * scale).ceil());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(s.drawSignature)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.outlineVariant, width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      if (_strokes.isEmpty)
                        Center(
                          child: Text(s.signHere, style: TextStyle(fontSize: 18, color: colors.outline)),
                        ),
                      // The line people sign on.
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 60,
                        child: Container(height: 1.5, color: colors.outlineVariant),
                      ),
                      Positioned.fill(
                        child: GestureDetector(
                          onPanStart: (d) => setState(() => _strokes.add([d.localPosition])),
                          onPanUpdate: (d) => setState(() => _strokes.last.add(d.localPosition)),
                          child: CustomPaint(painter: _SignaturePainter(_strokes, _inkWidth)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _strokes.isEmpty ? null : () => setState(_strokes.clear),
                      icon: const Icon(Icons.refresh),
                      label: Text(s.clear),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _strokes.isEmpty ? null : _save,
                      icon: const Icon(Icons.check),
                      label: Text(s.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.strokes, this.width);

  final List<List<Offset>> strokes;
  final double width;

  static void paintStrokes(Canvas canvas, List<List<Offset>> strokes, double width) {
    final paint = Paint()
      ..color = const Color(0xFF0D1B4C) // Dark blue ink.
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, width / 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final p in stroke.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) => paintStrokes(canvas, strokes, width);

  @override
  bool shouldRepaint(_SignaturePainter old) => true;
}
