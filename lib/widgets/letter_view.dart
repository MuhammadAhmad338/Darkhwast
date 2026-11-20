import 'package:flutter/foundation.dart' show Uint8List;
import 'package:material_ui/material_ui.dart';

import '../models/letter_template.dart';
import '../providers/branding_store.dart';
import '../services/letter_builder.dart';
import '../theme.dart';

/// Draws a finished letter on a white "page".
///
/// The same widget will be used in Step 2 to make the Urdu PDF, so what the
/// user sees here is what gets printed.
class LetterView extends StatelessWidget {
  const LetterView({
    super.key,
    required this.letter,
    this.fontSize = 15,
    this.letterhead,
    this.signature,
  });

  final BuiltLetter letter;
  final double fontSize;

  /// Pro: header at the top of the letter.
  final Letterhead? letterhead;

  /// Pro: signature picture (PNG) placed above the signer's name.
  final Uint8List? signature;

  /// Which block gets the signature: the first "signature" block (affidavits),
  /// otherwise the last block (the closing "Yours obediently, Name...").
  int get _signatureBlockIndex {
    final i = letter.blocks.indexWhere((b) => b.type == BlockType.signature);
    return i != -1 ? i : letter.blocks.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final urdu = letter.isRtl;
    final base = TextStyle(
      fontFamily: urdu ? urduFont : latinFont,
      fontFamilyFallback: const [latinFont, urduFont],
      fontSize: fontSize,
      // Nastaliq is already tall, so it needs less extra line spacing.
      height: urdu ? 1.9 : 1.5,
      color: Colors.black,
    );
    final gap = fontSize * 0.9;

    return Directionality(
      // The letter's direction follows the LETTER language, not the app's.
      textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
      child: DefaultTextStyle(
        style: base,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (letterhead != null && !letterhead!.isEmpty) _letterhead(base),
            for (final (i, block) in letter.blocks.indexed)
              Padding(
                padding: EdgeInsets.only(bottom: gap),
                child: signature != null && i == _signatureBlockIndex
                    ? _withSignature(block, base)
                    : _block(block, base),
              ),
          ],
        ),
      ),
    );
  }

  Widget _letterhead(TextStyle base) {
    final head = letterhead!;
    return Padding(
      padding: EdgeInsets.only(bottom: fontSize * 1.2),
      child: Column(
        children: [
          if (head.title.trim().isNotEmpty)
            Text(
              head.title,
              textAlign: TextAlign.center,
              style: _bold(base).copyWith(fontSize: fontSize * 1.45, fontFamily: _fontForText(head.title)),
            ),
          for (final line in head.lines.where((l) => l.trim().isNotEmpty))
            Text(
              line,
              textAlign: TextAlign.center,
              style: base.copyWith(fontSize: fontSize * 0.85, fontFamily: _fontForText(line)),
            ),
          SizedBox(height: fontSize * 0.4),
          Container(height: 1.6, color: Colors.black),
        ],
      ),
    );
  }

  /// The letterhead may be typed in English on an Urdu letter (or the other
  /// way round), so each line uses the font for its own script.
  static String _fontForText(String text) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(text) ? urduFont : latinFont;

  Widget _signatureImage() => Image.memory(
        signature!,
        height: fontSize * 3.2,
        fit: BoxFit.contain,
        gaplessPlayback: true,
      );

  /// The block with the signature picture added in the right place.
  Widget _withSignature(BuiltBlock block, TextStyle base) {
    if (block.type == BlockType.signature) {
      // Affidavit: picture above "DEPONENT".
      return Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(padding: EdgeInsets.only(top: fontSize * 0.5), child: _signatureImage()),
            Text(block.text, style: _bold(base), textAlign: TextAlign.center),
          ],
        ),
      );
    }
    // Letter: between "Yours obediently," and the name.
    final lines = block.text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(lines.first),
        Align(alignment: AlignmentDirectional.centerStart, child: _signatureImage()),
        if (lines.length > 1) Text(lines.skip(1).join('\n')),
      ],
    );
  }

  TextStyle _bold(TextStyle base) => base.copyWith(
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation('wght', 700)], // Needed for the Urdu variable font.
      );

  Widget _block(BuiltBlock block, TextStyle base) {
    final bold = _bold(base);

    switch (block.type) {
      case BlockType.heading:
        return Text(
          block.text,
          textAlign: TextAlign.center,
          style: bold.copyWith(fontSize: fontSize * 1.35, decoration: TextDecoration.underline),
        );

      case BlockType.subject:
        return Text(block.text, style: bold, textAlign: _align(block.align));

      case BlockType.paragraph:
        return Text(block.text, textAlign: block.align == null ? TextAlign.justify : _align(block.align));

      case BlockType.numbered:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < block.items.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: fontSize * 0.4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: fontSize * 2,
                      child: Text(BuiltLetter.numberLabel(i + 1, letter.language)),
                    ),
                    Expanded(child: Text(block.items[i], textAlign: TextAlign.justify)),
                  ],
                ),
              ),
          ],
        );

      case BlockType.signature:
        return Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: EdgeInsets.only(top: fontSize),
            child: Text(block.text, style: bold, textAlign: TextAlign.center),
          ),
        );

      case BlockType.note:
        return Container(
          padding: EdgeInsets.all(fontSize * 0.6),
          decoration: BoxDecoration(border: Border.all(color: Colors.black54)),
          child: Text(
            block.text,
            textAlign: TextAlign.center,
            style: base.copyWith(
              fontSize: fontSize * 0.8,
              color: Colors.black87,
              fontStyle: letter.isRtl ? FontStyle.normal : FontStyle.italic,
            ),
          ),
        );

      case BlockType.text:
        return Text(block.text, textAlign: _align(block.align));
    }
  }

  static TextAlign _align(String? align) => switch (align) {
        'center' => TextAlign.center,
        'end' => TextAlign.end,
        _ => TextAlign.start,
      };
}
