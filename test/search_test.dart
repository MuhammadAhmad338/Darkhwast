import 'package:darkhwast/models/letter_template.dart';
import 'package:darkhwast/services/template_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TemplateLibrary lib;
  setUpAll(() async => lib = await TemplateService(rootBundle).load());

  List<String> ids(String q) => lib.search(q).map((t) => t.id).toList();

  test('finds letters by English words, ignoring capitals', () {
    expect(ids('id card'), contains('police_lost_report'));
    expect(ids('Sick Leave'), containsAll(['leave_sick_student', 'leave_sick_employee']));
  });

  test('finds letters by Urdu words and by category name', () {
    expect(ids('چھٹی'), contains('leave_marriage'));
    expect(ids('bank'), hasLength(5));
  });

  test('nothing found for nonsense, empty for blank', () {
    expect(ids('xyzabc'), isEmpty);
    expect(ids('   '), isEmpty);
  });

  test('popular letters come from index.json', () {
    expect(lib.popular.first.id, 'leave_sick_student');
  });
}
