import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/letter_template.dart';

/// Loads assets/templates/index.json and every letter it lists.
class TemplateService {
  TemplateService(this.bundle);

  final AssetBundle bundle;

  static const folder = 'assets/templates';

  Future<TemplateLibrary> load() async {
    final index = jsonDecode(await bundle.loadString('$folder/index.json')) as Map<String, dynamic>;
    final categories = [
      for (final c in (index['categories'] as List)) LetterCategory.fromJson(c as Map<String, dynamic>),
    ];

    final templates = <String, LetterTemplate>{};
    for (final category in categories) {
      for (final id in category.letterIds) {
        final raw = await bundle.loadString('$folder/$id.json');
        try {
          templates[id] = LetterTemplate.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        } catch (e) {
          // Say which file is broken, so it is easy to fix.
          throw FormatException('Problem in $folder/$id.json: $e');
        }
      }
    }
    return TemplateLibrary(
      categories: categories,
      templates: templates,
      popularIds: [for (final id in (index['popular'] as List? ?? const [])) id.toString()],
    );
  }
}
