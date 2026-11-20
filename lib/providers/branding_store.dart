import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The header printed at the top of every letter (a Pro feature).
class Letterhead {
  const Letterhead({required this.title, required this.lines});

  /// Big bold line: a name or a shop / office name.
  final String title;

  /// Smaller lines underneath: address, phone, email.
  final List<String> lines;

  bool get isEmpty => title.trim().isEmpty && lines.every((l) => l.trim().isEmpty);

  /// Plain-text version, put at the top of copied / shared letters.
  String toPlainText() => [title, ...lines].where((l) => l.trim().isNotEmpty).join('\n');
}

/// The user's letterhead and signature (Pro features), saved on the phone.
class BrandingStore extends ChangeNotifier {
  /// [_folder] is only passed in tests; normally the app's private folder is used.
  BrandingStore(this._prefs, [this._folder]);

  final SharedPreferences _prefs;
  Directory? _folder;
  Uint8List? _signature;

  static const _titleKey = 'letterhead_title';
  static const _linesKey = 'letterhead_lines';
  static const _letterheadOnKey = 'letterhead_on';
  static const _signatureOnKey = 'signature_on';
  static const _signatureFile = 'signature.png';

  Letterhead get letterhead => Letterhead(
        title: _prefs.getString(_titleKey) ?? '',
        lines: _prefs.getStringList(_linesKey) ?? const [],
      );
  bool get letterheadOn => _prefs.getBool(_letterheadOnKey) ?? true;

  /// The signature as a PNG picture, or null if none was drawn.
  Uint8List? get signature => _signature;
  bool get signatureOn => _prefs.getBool(_signatureOnKey) ?? true;

  Future<Directory> _dir() async => _folder ??= await getApplicationSupportDirectory();

  /// Reads the saved signature picture from the phone.
  Future<void> load() async {
    try {
      final file = File('${(await _dir()).path}/$_signatureFile');
      if (await file.exists()) _signature = await file.readAsBytes();
    } catch (e) {
      debugPrint('Branding: could not load signature ($e)');
    }
    notifyListeners();
  }

  Future<void> saveLetterhead(Letterhead value, {required bool on}) async {
    await _prefs.setString(_titleKey, value.title.trim());
    await _prefs.setStringList(_linesKey, [for (final l in value.lines) l.trim()]);
    await _prefs.setBool(_letterheadOnKey, on);
    notifyListeners();
  }

  Future<void> saveSignature(Uint8List png) async {
    await File('${(await _dir()).path}/$_signatureFile').writeAsBytes(png, flush: true);
    _signature = png;
    await _prefs.setBool(_signatureOnKey, true);
    notifyListeners();
  }

  Future<void> deleteSignature() async {
    final file = File('${(await _dir()).path}/$_signatureFile');
    if (await file.exists()) await file.delete();
    _signature = null;
    notifyListeners();
  }

  Future<void> setSignatureOn(bool on) async {
    await _prefs.setBool(_signatureOnKey, on);
    notifyListeners();
  }
}
