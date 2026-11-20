import 'package:intl/intl.dart';

import '../models/letter_template.dart';

/// One finished piece of a letter (placeholders already filled in).
class BuiltBlock {
  const BuiltBlock({required this.type, this.text = '', this.items = const [], this.align});

  final BlockType type;
  final String text;
  final List<String> items;
  final String? align;
}

/// A finished letter, ready to show, copy, share or turn into a PDF.
class BuiltLetter {
  const BuiltLetter({required this.language, required this.blocks});

  final String language;
  final List<BuiltBlock> blocks;

  bool get isRtl => language == 'ur';

  /// Number shown before each item of a numbered list.
  static String numberLabel(int n, String language) => language == 'ur' ? '$n۔' : '$n.';

  /// Plain text version, used for Copy and WhatsApp.
  String toPlainText() {
    final parts = <String>[];
    for (final b in blocks) {
      if (b.type == BlockType.numbered) {
        parts.add([
          for (var i = 0; i < b.items.length; i++) '${numberLabel(i + 1, language)} ${b.items[i]}',
        ].join('\n'));
      } else {
        parts.add(b.text);
      }
    }
    return parts.join('\n\n');
  }
}

/// Fills a template's placeholders with the user's answers.
///
/// Placeholder rules (also explained in assets/templates/README.md):
///  * `{name}`       → the value the user typed for field "name".
///  * `{today}`      → today's date.
///  * `{gender:boy=کا طالب علم|girl=کی طالبہ}` → picks text by the field's
///    value. `*` means "any other value".
///  * If an optional field is left empty, every line that uses it is removed,
///    and a block left with no text is removed too.
class LetterBuilder {
  LetterBuilder({
    required this.template,
    required this.values,
    required this.language,
    DateTime? today,
  }) : today = today ?? DateTime.now();

  final LetterTemplate template;

  /// Field key → raw value. Dates are stored as yyyy-MM-dd, dropdowns as the
  /// option's value.
  final Map<String, String> values;
  final String language;
  final DateTime today;

  static String formatDate(DateTime date, String language) =>
      DateFormat('d MMMM yyyy', language).format(date);

  BuiltLetter build() {
    final blocks = template.letter[language] ?? template.letter['en'] ?? const [];
    final built = <BuiltBlock>[];
    for (final block in blocks) {
      if (block.type == BlockType.numbered) {
        final items = [
          for (final item in block.items) ?_fillText(item),
        ];
        if (items.isNotEmpty) {
          built.add(BuiltBlock(type: block.type, items: items, align: block.align));
        }
      } else {
        final text = _fillText(block.text);
        if (text != null) built.add(BuiltBlock(type: block.type, text: text, align: block.align));
      }
    }
    return BuiltLetter(language: language, blocks: built);
  }

  /// Fills every line of [text]. Returns null if nothing is left.
  String? _fillText(String text) {
    final lines = <String>[];
    for (final line in text.split('\n')) {
      final result = _resolve(line, 0);
      if (!result.usedEmptyField) lines.add(result.text);
    }
    final joined = lines.join('\n').trim();
    return joined.isEmpty ? null : joined;
  }

  _Resolved _resolve(String text, int depth) {
    final out = StringBuffer();
    var usedEmpty = false;
    var i = 0;
    while (i < text.length) {
      if (text[i] == '{') {
        final end = _matchingBrace(text, i);
        if (end == -1) {
          out.write(text.substring(i));
          break;
        }
        final r = _placeholder(text.substring(i + 1, end), depth);
        out.write(r.text);
        usedEmpty = usedEmpty || r.usedEmptyField;
        i = end + 1;
      } else {
        out.write(text[i]);
        i++;
      }
    }
    return _Resolved(out.toString(), usedEmpty);
  }

  _Resolved _placeholder(String inner, int depth) {
    final colon = inner.indexOf(':');
    if (colon == -1) {
      final value = _valueFor(inner.trim());
      return _Resolved(value, value.isEmpty);
    }

    // Choice: {key:a=text A|b=text B|*=anything else}
    final key = inner.substring(0, colon).trim();
    final current = values[key] ?? '';
    String? chosen;
    String? fallback;
    for (final option in _splitTopLevel(inner.substring(colon + 1))) {
      final eq = option.indexOf('=');
      if (eq == -1) continue;
      final name = option.substring(0, eq).trim();
      final optionText = option.substring(eq + 1);
      if (name == current) chosen = optionText;
      if (name == '*') fallback = optionText;
    }
    final picked = chosen ?? fallback ?? '';
    // Choice text may itself contain placeholders, e.g. {since_date}.
    return depth < 3 ? _resolve(picked, depth + 1) : _Resolved(picked, false);
  }

  String _valueFor(String key) {
    if (key == 'today') return formatDate(today, language);

    final field = template.field(key);
    if (field == null) return '{$key}'; // Left visible so template mistakes are easy to spot.

    final raw = (values[key] ?? '').trim();
    if (raw.isEmpty) return '';

    switch (field.type) {
      case FieldType.date:
        final date = DateTime.tryParse(raw);
        return date == null ? raw : formatDate(date, language);
      case FieldType.dropdown:
        return field.optionFor(raw)?.text.get(language) ?? raw;
      default:
        // Multi-line answers (like an address) are joined into one line.
        var value = raw.split(RegExp(r'\s*\n\s*')).where((l) => l.isNotEmpty).join(', ');
        if (field.type == FieldType.cnic || field.type == FieldType.phone) {
          // A "word joiner" after each dash stops 35202-1234567-1 being split
          // across two lines.
          value = value.replaceAll('-', '-\u2060');
        }
        return _keepLeftToRight(value);
    }
  }

  static final _arabicScript = RegExp(r'[\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF]');

  /// In an Urdu letter, a value with no Urdu letters in it (CNIC, phone,
  /// "A-123456", an English name) is marked as left-to-right. Without this,
  /// 35202-1234567-1 is shown backwards as 1-1234567-35202.
  String _keepLeftToRight(String value) {
    if (language != 'ur' || _arabicScript.hasMatch(value)) return value;
    return '\u2066$value\u2069'; // Left-to-right isolate … pop isolate.
  }

  static int _matchingBrace(String text, int start) {
    var depth = 0;
    for (var i = start; i < text.length; i++) {
      if (text[i] == '{') depth++;
      if (text[i] == '}') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }

  /// Splits "a=x|b={y}" on | characters that are not inside { }.
  static List<String> _splitTopLevel(String text) {
    final parts = <String>[];
    var depth = 0;
    var start = 0;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (c == '{') depth++;
      if (c == '}') depth--;
      if (c == '|' && depth == 0) {
        parts.add(text.substring(start, i));
        start = i + 1;
      }
    }
    parts.add(text.substring(start));
    return parts;
  }
}

class _Resolved {
  const _Resolved(this.text, this.usedEmptyField);
  final String text;
  final bool usedEmptyField;
}
