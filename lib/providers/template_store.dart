import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/letter_template.dart';
import '../services/template_service.dart';

/// Loads all categories and letter templates once, and tells screens when
/// they are ready (or if a template file is broken).
class TemplateStore extends ChangeNotifier {
  TemplateStore();

  /// Used by tests to start with templates already loaded.
  TemplateStore.loaded(TemplateLibrary library) : _library = library;

  TemplateLibrary? _library;
  Object? _error;

  TemplateLibrary? get library => _library;
  Object? get error => _error;
  bool get isLoading => _library == null && _error == null;

  Future<void> load(AssetBundle bundle) async {
    try {
      _library = await TemplateService(bundle).load();
    } catch (e) {
      _error = e;
    }
    notifyListeners();
  }
}
