import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/branding_store.dart';
import 'letter_builder.dart';

/// Copy and WhatsApp. (Share PDF and Print are added in Step 2.)
class ShareService {
  /// Line added at the end of letters shared by free users.
  static String madeWithLine(String language) =>
      language == 'ur' ? '— لیٹر رائٹر ایپ سے تیار کردہ' : '— Made with Letter Writer app';

  /// The text that is copied or sent on WhatsApp.
  /// Pro users: their letterhead on top (if set), and no "Made with" line.
  static String composeText(BuiltLetter letter, {required bool isPro, Letterhead? letterhead}) {
    final body = letter.toPlainText();
    if (!isPro) return '$body\n\n${madeWithLine(letter.language)}';
    if (letterhead == null || letterhead.isEmpty) return body;
    return '${letterhead.toPlainText()}\n\n$body';
  }

  static Future<void> copyText(String text) => Clipboard.setData(ClipboardData(text: text));

  /// Opens WhatsApp with the letter text ready to send.
  /// Returns false if WhatsApp is not installed.
  static Future<bool> sendToWhatsApp(String text) async {
    final uri = Uri.parse('whatsapp://send?text=${Uri.encodeComponent(text)}');
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
