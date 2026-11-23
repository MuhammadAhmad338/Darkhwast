// Dart versions of the JSON files in assets/templates/.
// See assets/templates/README.md for what each JSON key means.

/// Text in several languages, e.g. {"en": "Class", "ur": "جماعت"}.
class LocalizedText {
  const LocalizedText(this.values);

  final Map<String, String> values;

  factory LocalizedText.fromJson(Object? json) {
    if (json is String) return LocalizedText({'en': json});
    if (json is Map) {
      return LocalizedText(json.map((k, v) => MapEntry(k.toString(), v.toString())));
    }
    return const LocalizedText({});
  }

  /// Text for [lang], falling back to English if that language is missing.
  String get(String lang) => values[lang] ?? values['en'] ?? '';
}

/// The kinds of input a form field can have.
/// Note: `cnic` now means any ID / passport number (any country). The name is
/// kept so templates and details people already saved keep working.
enum FieldType { text, multiline, number, phone, cnic, date, dropdown }

/// One choice in a dropdown field.
class FieldOption {
  const FieldOption({required this.value, required this.label, required this.text});

  /// Saved value, used in choice placeholders like {gender:boy=...|girl=...}.
  final String value;

  /// What the user sees in the dropdown.
  final LocalizedText label;

  /// What is written in the letter for {key}. Defaults to [label].
  final LocalizedText text;

  factory FieldOption.fromJson(Map<String, dynamic> json) {
    final label = LocalizedText.fromJson(json['label']);
    return FieldOption(
      value: json['value'] as String,
      label: label,
      text: json['text'] == null ? label : LocalizedText.fromJson(json['text']),
    );
  }
}

/// One box in the form.
class FieldDef {
  const FieldDef({
    required this.key,
    required this.type,
    required this.label,
    this.hint,
    this.required = true,
    this.profileKey,
    this.options = const [],
    this.defaultValue,
  });

  final String key;
  final FieldType type;
  final LocalizedText label;
  final LocalizedText? hint;
  final bool required;

  /// If set, the field is auto-filled from (and saved to) the user's details.
  /// One of: name, father_name, cnic, phone, address, city.
  final String? profileKey;

  final List<FieldOption> options;
  final String? defaultValue;

  factory FieldDef.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'text';
    final type = FieldType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => throw FormatException('Unknown field type "$typeName" in field ${json['key']}'),
    );
    return FieldDef(
      key: json['key'] as String,
      type: type,
      label: LocalizedText.fromJson(json['label']),
      hint: json['hint'] == null ? null : LocalizedText.fromJson(json['hint']),
      required: json['required'] as bool? ?? true,
      profileKey: json['profile'] as String?,
      options: [
        for (final o in (json['options'] as List? ?? const []))
          FieldOption.fromJson(o as Map<String, dynamic>),
      ],
      defaultValue: json['default'] as String?,
    );
  }

  FieldOption? optionFor(String? value) {
    for (final o in options) {
      if (o.value == value) return o;
    }
    return null;
  }
}

/// How a piece of the letter is drawn.
enum BlockType {
  /// Lines kept as written (address, salutation, closing).
  text,

  /// Body paragraph, justified.
  paragraph,

  /// Bold subject line.
  subject,

  /// Centered, bold, underlined title (e.g. AFFIDAVIT).
  heading,

  /// Auto-numbered list (affidavit statements).
  numbered,

  /// Lines pushed to the end side of the page (deponent signature).
  signature,

  /// Small boxed note (e.g. stamp-paper instructions).
  note,
}

/// One piece of a letter, before placeholders are filled in.
class LetterBlock {
  const LetterBlock({required this.type, this.text = '', this.items = const [], this.align});

  final BlockType type;
  final String text;
  final List<String> items;

  /// Optional: "start", "center" or "end".
  final String? align;

  factory LetterBlock.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'text';
    final type = BlockType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => throw FormatException('Unknown block type "$typeName"'),
    );
    return LetterBlock(
      type: type,
      text: json['text'] as String? ?? '',
      items: [for (final i in (json['items'] as List? ?? const [])) i.toString()],
      align: json['align'] as String?,
    );
  }
}

/// A whole letter template: its form and its text in each language.
class LetterTemplate {
  const LetterTemplate({
    required this.id,
    required this.title,
    required this.fields,
    required this.letter,
  });

  final String id;
  final LocalizedText title;
  final List<FieldDef> fields;

  /// Language code → the letter's blocks in that language.
  final Map<String, List<LetterBlock>> letter;

  List<String> get languages => letter.keys.toList();

  factory LetterTemplate.fromJson(Map<String, dynamic> json) {
    final letterJson = json['letter'] as Map<String, dynamic>;
    return LetterTemplate(
      id: json['id'] as String,
      title: LocalizedText.fromJson(json['title']),
      fields: [
        for (final f in (json['fields'] as List)) FieldDef.fromJson(f as Map<String, dynamic>),
      ],
      letter: letterJson.map(
        (lang, blocks) => MapEntry(lang, [
          for (final b in (blocks as List)) LetterBlock.fromJson(b as Map<String, dynamic>),
        ]),
      ),
    );
  }

  FieldDef? field(String key) {
    for (final f in fields) {
      if (f.key == key) return f;
    }
    return null;
  }
}

/// A category on the home screen.
class LetterCategory {
  const LetterCategory({
    required this.id,
    required this.icon,
    required this.title,
    required this.letterIds,
  });

  final String id;
  final String icon;
  final LocalizedText title;
  final List<String> letterIds;

  factory LetterCategory.fromJson(Map<String, dynamic> json) => LetterCategory(
        id: json['id'] as String,
        icon: json['icon'] as String? ?? '',
        title: LocalizedText.fromJson(json['title']),
        letterIds: [for (final id in (json['letters'] as List? ?? const [])) id.toString()],
      );
}

/// Everything loaded from assets/templates/.
class TemplateLibrary {
  const TemplateLibrary({required this.categories, required this.templates, this.popularIds = const []});

  final List<LetterCategory> categories;
  final Map<String, LetterTemplate> templates;

  /// Letters shown in "Popular letters" on the home screen (from index.json).
  final List<String> popularIds;

  List<LetterTemplate> lettersIn(LetterCategory category) => [
        for (final id in category.letterIds)
          if (templates[id] != null) templates[id]!,
      ];

  List<LetterTemplate> get popular => [
        for (final id in popularIds)
          if (templates[id] != null) templates[id]!,
      ];

  /// The category a letter belongs to.
  LetterCategory? categoryOf(String letterId) {
    for (final c in categories) {
      if (c.letterIds.contains(letterId)) return c;
    }
    return null;
  }

  /// Letters whose name or category matches [query], in English or Urdu.
  List<LetterTemplate> search(String query) {
    final words = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    final results = <LetterTemplate>[];
    for (final category in categories) {
      for (final letter in lettersIn(category)) {
        final haystack = [
          ...letter.title.values.values,
          ...category.title.values.values,
        ].join(' ').toLowerCase();
        if (words.every(haystack.contains)) results.add(letter);
      }
    }
    return results;
  }
}
