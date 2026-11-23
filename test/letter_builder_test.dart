import 'package:darkhwast/models/letter_template.dart';
import 'package:darkhwast/services/letter_builder.dart';
import 'package:darkhwast/widgets/input_formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

LetterTemplate _template(List<Map<String, dynamic>> blocks) => LetterTemplate.fromJson({
      'id': 'test',
      'title': {'en': 'Test', 'ur': 'ٹیسٹ'},
      'fields': [
        {'key': 'name', 'type': 'text', 'label': 'Name'},
        {'key': 'roll_no', 'type': 'text', 'label': 'Roll', 'required': false},
        {'key': 'day', 'type': 'date', 'label': 'Day'},
        {'key': 'cnic', 'type': 'cnic', 'label': 'CNIC'},
        {
          'key': 'gender',
          'type': 'dropdown',
          'label': 'Gender',
          'options': [
            {'value': 'boy', 'label': {'en': 'Boy', 'ur': 'لڑکا'}},
            {'value': 'girl', 'label': {'en': 'Girl', 'ur': 'لڑکی'}},
          ],
        },
      ],
      'letter': {'en': blocks, 'ur': blocks},
    });

String _build(List<Map<String, dynamic>> blocks, Map<String, String> values, {String lang = 'en'}) =>
    LetterBuilder(template: _template(blocks), values: values, language: lang, today: DateTime(2026, 11, 20))
        .build()
        .toPlainText();

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
  });

  test('fills simple placeholders and today', () {
    expect(
      _build([{'type': 'text', 'text': 'Name: {name}, Date: {today}'}], {'name': 'Ali'}),
      'Name: Ali, Date: 20 November 2026',
    );
  });

  test('formats dates in Urdu', () {
    expect(_build([{'type': 'text', 'text': '{day}'}], {'day': '2026-03-05'}, lang: 'ur'), '5 مارچ 2026');
  });

  test('removes a line whose optional field is empty', () {
    final blocks = [{'type': 'text', 'text': 'Name: {name}\nRoll No: {roll_no}\nEnd'}];
    expect(_build(blocks, {'name': 'Ali'}), 'Name: Ali\nEnd');
    expect(_build(blocks, {'name': 'Ali', 'roll_no': '7'}), 'Name: Ali\nRoll No: 7\nEnd');
  });

  test('removes a whole block left empty', () {
    final blocks = [
      {'type': 'paragraph', 'text': '{roll_no}'},
      {'type': 'text', 'text': 'After'},
    ];
    expect(_build(blocks, {}), 'After');
  });

  test('choices pick by value, with * as fallback and nested placeholders', () {
    final blocks = [{'type': 'text', 'text': '{gender:boy=He {name}|*=She {name}}'}];
    expect(_build(blocks, {'gender': 'boy', 'name': 'Ali'}), 'He Ali');
    expect(_build(blocks, {'gender': 'girl', 'name': 'Sara'}), 'She Sara');
  });

  test('dropdown placeholder writes the option text in the letter language', () {
    final blocks = [{'type': 'text', 'text': '{gender}'}];
    expect(_build(blocks, {'gender': 'girl'}, lang: 'ur'), 'لڑکی');
  });

  test('in Urdu, values without Urdu letters are kept left-to-right', () {
    final blocks = [{'type': 'text', 'text': 'نام {name}'}];
    expect(_build(blocks, {'name': '35202-1234567-1'}, lang: 'ur'), 'نام \u206635202-1234567-1\u2069');
    expect(_build(blocks, {'name': 'علی'}, lang: 'ur'), 'نام علی');
    expect(_build(blocks, {'name': 'Ali'}), 'نام Ali');
  });

  test('a CNIC is never split across lines at its dashes', () {
    expect(_build([{'type': 'text', 'text': '{cnic}'}], {'cnic': '35202-1234567-1'}), '35202-\u20601234567-\u20601');
  });

  test('multi-line answers become one line', () {
    expect(_build([{'type': 'text', 'text': 'At {name}.'}], {'name': 'House 5\nStreet 2\n'}), 'At House 5, Street 2.');
  });

  test('numbered items drop empty ones and use Urdu numbering', () {
    final blocks = [
      {'type': 'numbered', 'items': ['A {name}', 'B {roll_no}', 'C']},
    ];
    expect(_build(blocks, {'name': 'علی'}, lang: 'ur'), '1۔ A علی\n2۔ C');
  });

  test('ID number and phone accept international formats', () {
    // ID / passport numbers from different countries.
    expect(idPattern.hasMatch('35202-1234567-1'), isTrue); // Pakistan CNIC
    expect(idPattern.hasMatch('AB1234567'), isTrue); // passport
    expect(idPattern.hasMatch('123 456 789'), isTrue);
    expect(idPattern.hasMatch('A'), isFalse); // too short
    expect(idPattern.hasMatch('12#45'), isFalse); // odd symbols
    // Phone numbers from different countries.
    expect(phonePattern.hasMatch('+14155550123'), isTrue);
    expect(phonePattern.hasMatch('03001234567'), isTrue);
    expect(phonePattern.hasMatch('+447911123456'), isTrue);
    expect(phonePattern.hasMatch('12345'), isFalse);
  });
}
