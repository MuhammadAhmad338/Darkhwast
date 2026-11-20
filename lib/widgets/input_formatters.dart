import 'package:flutter/services.dart';

/// Turns typed digits into the CNIC format 12345-1234567-1 automatically.
class CnicInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 13 ? digits.substring(0, 13) : digits;
    final out = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i == 5 || i == 12) out.write('-');
      out.write(limited[i]);
    }
    final text = out.toString();
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

final cnicPattern = RegExp(r'^\d{5}-\d{7}-\d$');
final phonePattern = RegExp(r'^\+?\d{10,13}$');
