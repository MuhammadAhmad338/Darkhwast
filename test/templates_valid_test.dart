// Checks EVERY template in assets/templates/ for common mistakes.
// Run this after adding or editing a template:   flutter test

import 'dart:convert';
import 'dart:io';

import 'package:darkhwast/models/letter_template.dart';
import 'package:darkhwast/services/letter_builder.dart';
import 'package:darkhwast/services/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
  });

  final index = jsonDecode(File('assets/templates/index.json').readAsStringSync()) as Map<String, dynamic>;
  final categories = [
    for (final c in index['categories'] as List) LetterCategory.fromJson(c as Map<String, dynamic>),
  ];
  final ids = [for (final c in categories) ...c.letterIds];

  test('every letter listed in index.json has a file, and none is listed twice', () {
    expect(ids.toSet().length, ids.length, reason: 'A letter id is listed twice in index.json');
    for (final id in ids) {
      expect(File('assets/templates/$id.json').existsSync(), isTrue, reason: 'Missing file for "$id"');
    }
  });

  test('every "popular" letter exists', () {
    for (final id in (index['popular'] as List? ?? const [])) {
      expect(ids, contains(id), reason: 'Popular letter "$id" is not in any category');
    }
  });

  test('every template file is listed in index.json', () {
    final files = Directory('assets/templates')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((name) => name.endsWith('.json') && name != 'index.json')
        .map((name) => name.replaceAll('.json', ''));
    for (final id in files) {
      expect(ids, contains(id), reason: '$id.json exists but is not listed in index.json');
    }
  });

  for (final id in ids) {
    group(id, () {
      late LetterTemplate t;
      setUp(() {
        t = LetterTemplate.fromJson(
          jsonDecode(File('assets/templates/$id.json').readAsStringSync()) as Map<String, dynamic>,
        );
      });

      test('id matches file name, and has English and Urdu', () {
        expect(t.id, id);
        expect(t.letter.keys, containsAll(['en', 'ur']));
        expect(t.title.values.keys, containsAll(['en', 'ur']));
        for (final f in t.fields) {
          expect(f.label.values.keys, containsAll(['en', 'ur']), reason: 'Field ${f.key} label');
          if (f.profileKey != null) {
            expect(ProfileRepository.keys, contains(f.profileKey), reason: 'Field ${f.key} profile');
          }
          if (f.type == FieldType.dropdown) {
            expect(f.options, isNotEmpty, reason: 'Dropdown ${f.key} has no options');
            if (f.defaultValue != null) {
              expect(f.optionFor(f.defaultValue), isNotNull, reason: 'Dropdown ${f.key} default');
            }
          }
        }
      });

      test('every placeholder uses a real field and real option names', () {
        final keys = {for (final f in t.fields) f.key, 'today'};
        for (final entry in t.letter.entries) {
          for (final text in _allTexts(entry.value)) {
            for (final m in RegExp(r'\{(\w+)').allMatches(text)) {
              expect(keys, contains(m.group(1)), reason: '[${entry.key}] unknown placeholder in: $text');
            }
            for (final choice in _choices(text)) {
              final field = t.field(choice.key);
              expect(field?.type, FieldType.dropdown,
                  reason: '[${entry.key}] {${choice.key}:...} must use a dropdown field');
              for (final name in choice.names.where((n) => n != '*')) {
                expect(field!.optionFor(name), isNotNull,
                    reason: '[${entry.key}] "${choice.key}" has no option "$name"');
              }
            }
          }
        }
      });

      for (final lang in ['en', 'ur']) {
        test('builds fully in $lang (all fields filled, and optional fields empty)', () {
          for (final fillOptional in [true, false]) {
            for (final values in _sampleValueSets(t, fillOptional)) {
              final text = LetterBuilder(template: t, values: values, language: lang).build().toPlainText();
              expect(text, isNot(contains('{')), reason: 'Placeholder left in $lang letter:\n$text');
              expect(text, isNot(contains('}')));
              expect(text.trim(), isNotEmpty);
            }
          }
        });
      }
    });
  }
}

Iterable<String> _allTexts(List<LetterBlock> blocks) sync* {
  for (final b in blocks) {
    if (b.text.isNotEmpty) yield b.text;
    yield* b.items;
  }
}

/// Finds {key:a=...|b=...} and returns the key and option names.
Iterable<({String key, List<String> names})> _choices(String text) sync* {
  for (final m in RegExp(r'\{(\w+):').allMatches(text)) {
    var depth = 1;
    var i = m.end;
    final start = m.end;
    for (; i < text.length && depth > 0; i++) {
      if (text[i] == '{') depth++;
      if (text[i] == '}') depth--;
    }
    final body = text.substring(start, i - 1);
    // Split on | outside nested braces.
    final names = <String>[];
    var d = 0;
    var partStart = 0;
    for (var j = 0; j <= body.length; j++) {
      if (j == body.length || (body[j] == '|' && d == 0)) {
        final part = body.substring(partStart, j);
        names.add(part.split('=').first.trim());
        partStart = j + 1;
      } else if (body[j] == '{') {
        d++;
      } else if (body[j] == '}') {
        d--;
      }
    }
    yield (key: m.group(1)!, names: names);
  }
}

/// One set of answers per dropdown option, so every choice branch is tried.
List<Map<String, String>> _sampleValueSets(LetterTemplate t, bool fillOptional) {
  Map<String, String> base() => {
        for (final f in t.fields)
          if (f.required || fillOptional)
            f.key: switch (f.type) {
              FieldType.date => '2026-11-20',
              FieldType.cnic => '35202-1234567-1',
              FieldType.phone => '+14155550123',
              FieldType.number => '12345678901234',
              FieldType.dropdown => f.defaultValue ?? f.options.first.value,
              _ => 'Sample ${f.key}',
            },
      };

  final sets = [base()];
  for (final f in t.fields.where((f) => f.type == FieldType.dropdown)) {
    for (final o in f.options) {
      sets.add(base()..[f.key] = o.value);
    }
  }
  return sets;
}
