import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/letter_template.dart';
import '../providers/app_settings.dart';
import '../services/profile_repository.dart';
import '../services/letter_builder.dart';
import '../theme.dart';
import '../widgets/input_formatters.dart';
import 'preview_screen.dart';

/// The short form for one letter. Its boxes come from the template's "fields".
class LetterFormScreen extends StatefulWidget {
  const LetterFormScreen({
    super.key,
    required this.template,
    this.initialValues,
    this.initialLanguage,
  });

  final LetterTemplate template;

  /// Used when re-opening a saved letter to edit it.
  final Map<String, String>? initialValues;
  final String? initialLanguage;

  @override
  State<LetterFormScreen> createState() => _LetterFormScreenState();
}

class _LetterFormScreenState extends State<LetterFormScreen> {
  final _formKey = GlobalKey<FormState>();

  /// Typed boxes (text, number, CNIC, phone...). Also shows the chosen date.
  final _controllers = <String, TextEditingController>{};

  /// Dropdown choices and dates (yyyy-MM-dd).
  final _choices = <String, String>{};

  late String _letterLang;

  /// The language the date boxes are currently written in.
  String? _shownDateLang;

  LetterTemplate get template => widget.template;

  @override
  void initState() {
    super.initState();
    final appLang = context.read<AppSettings>().lang;
    final preferred = widget.initialLanguage ?? appLang;
    _letterLang = template.languages.contains(preferred) ? preferred : template.languages.first;

    final profile = context.read<ProfileRepository>();
    final initial = widget.initialValues ?? const {};

    for (final field in template.fields) {
      final saved = initial[field.key];
      switch (field.type) {
        case FieldType.dropdown:
          _choices[field.key] = saved ?? field.defaultValue ?? field.options.first.value;
        case FieldType.date:
          _controllers[field.key] = TextEditingController();
          if (saved != null && saved.isNotEmpty) _choices[field.key] = saved;
        default:
          final fromProfile = field.profileKey == null ? null : profile.get(field.profileKey!);
          _controllers[field.key] = TextEditingController(text: saved ?? fromProfile ?? '')
            // Update the progress bar while typing.
            ..addListener(_onTyping);
      }
    }
  }

  int _filledCount = -1;

  void _onTyping() {
    final count = _filledRequired();
    if (count != _filledCount) setState(() => _filledCount = count);
  }

  /// Is this box answered?
  bool _isFilled(FieldDef field) => switch (field.type) {
        FieldType.dropdown => true,
        FieldType.date => (_choices[field.key] ?? '').isNotEmpty,
        _ => _controllers[field.key]!.text.trim().isNotEmpty,
      };

  int _filledRequired() => template.fields.where((f) => f.required && _isFilled(f)).length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs at the start and whenever AppSettings changes: dates are re-written
    // if the app language changed.
    final appLang = context.watch<AppSettings>().lang;
    if (appLang != _shownDateLang) _refreshDateTexts();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Dates are shown in the app's language.
  void _refreshDateTexts() {
    final appLang = context.read<AppSettings>().lang;
    _shownDateLang = appLang;
    for (final field in template.fields.where((f) => f.type == FieldType.date)) {
      final date = DateTime.tryParse(_choices[field.key] ?? '');
      _controllers[field.key]!.text = date == null ? '' : LetterBuilder.formatDate(date, appLang);
    }
  }

  Future<void> _pickDate(FieldDef field) async {
    final now = DateTime.now();
    final current = DateTime.tryParse(_choices[field.key] ?? '');
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    setState(() {
      _choices[field.key] =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      _refreshDateTexts();
    });
  }

  Future<void> _submit(AppStrings s) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.fixErrors)));
      return;
    }

    final values = <String, String>{};
    for (final field in template.fields) {
      final isChoice = field.type == FieldType.dropdown || field.type == FieldType.date;
      values[field.key] = isChoice ? (_choices[field.key] ?? '') : _controllers[field.key]!.text.trim();
    }

    // Remember the user's own details for next time.
    final profile = context.read<ProfileRepository>();
    for (final field in template.fields) {
      if (field.profileKey != null) await profile.save(field.profileKey!, values[field.key]!);
    }

    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PreviewScreen(template: template, values: values, language: _letterLang),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>().strings;
    final total = template.fields.where((f) => f.required).length;
    final done = _filledRequired();

    return Scaffold(
      appBar: AppBar(
        title: Text(template.title.get(s.lang)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: _ProgressBar(label: s.progress(done, total), value: total == 0 ? 1 : done / total),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            // Affidavits and police letters: remind people this is only a template.
            if (template.id.startsWith('affidavit_') || template.id.startsWith('police_')) ...[
              _TemplateNote(text: s.templateNote),
              const SizedBox(height: 20),
            ],
            if (template.languages.length > 1) ...[
              _LetterLanguagePicker(
                strings: s,
                value: _letterLang,
                languages: template.languages,
                onChanged: (lang) => setState(() => _letterLang = lang),
              ),
              const SizedBox(height: 20),
            ],
            for (final field in template.fields) ...[
              _FieldLabel(
                text: field.label.get(s.lang),
                optional: field.required ? null : s.optional,
                done: field.type != FieldType.dropdown && _isFilled(field),
              ),
              const SizedBox(height: 6),
              _buildField(field, s),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: () => _submit(s),
            icon: const Icon(Icons.check_circle, size: 28),
            label: Text(s.makeLetter),
          ),
        ),
      ),
    );
  }

  Widget _buildField(FieldDef field, AppStrings s) {
    final appLang = s.lang;
    final hint = field.hint?.get(_letterLang);

    String? requiredCheck(String? v) =>
        field.required && (v == null || v.trim().isEmpty) ? s.pleaseFill : null;

    switch (field.type) {
      case FieldType.dropdown:
        return DropdownButtonFormField<String>(
          initialValue: _choices[field.key],
          isExpanded: true,
          decoration: const InputDecoration(),
          items: [
            for (final o in field.options)
              DropdownMenuItem(value: o.value, child: Text(o.label.get(appLang))),
          ],
          onChanged: (v) => setState(() => _choices[field.key] = v!),
        );

      case FieldType.date:
        return TextFormField(
          controller: _controllers[field.key],
          readOnly: true,
          onTap: () => _pickDate(field),
          decoration: InputDecoration(
            hintText: s.tapToChooseDate,
            suffixIcon: const Icon(Icons.calendar_month),
          ),
          validator: requiredCheck,
        );

      case FieldType.cnic:
        // ID / passport number: any country's format is accepted.
        return TextFormField(
          controller: _controllers[field.key],
          keyboardType: TextInputType.visiblePassword, // letters + numbers, no autocorrect
          textDirection: TextDirection.ltr,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(hintText: hint ?? 'e.g. AB1234567'),
          validator: (v) {
            final empty = requiredCheck(v);
            if (empty != null) return empty;
            if (v != null && v.isNotEmpty && !idPattern.hasMatch(v.trim())) return s.idError;
            return null;
          },
        );

      case FieldType.phone:
        return TextFormField(
          controller: _controllers[field.key],
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
          decoration: InputDecoration(hintText: '+14155550123'),
          validator: (v) {
            final empty = requiredCheck(v);
            if (empty != null) return empty;
            if (v != null && v.isNotEmpty && !phonePattern.hasMatch(v)) return s.phoneError;
            return null;
          },
        );

      case FieldType.number:
        return TextFormField(
          controller: _controllers[field.key],
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(hintText: hint),
          validator: requiredCheck,
        );

      case FieldType.text:
      case FieldType.multiline:
        // Typing direction and font follow the letter's language.
        final urdu = _letterLang == 'ur';
        final multiline = field.type == FieldType.multiline;
        return TextFormField(
          controller: _controllers[field.key],
          textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
          style: TextStyle(fontFamily: urdu ? urduFont : null, fontSize: 17),
          minLines: multiline ? 2 : 1,
          maxLines: multiline ? 4 : 1,
          textCapitalization: urdu ? TextCapitalization.none : TextCapitalization.words,
          decoration: InputDecoration(hintText: hint),
          validator: requiredCheck,
        );
    }
  }
}

/// The field's name, shown above its box (easier to read than a floating label,
/// and long Urdu labels are never cut off).
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, this.optional, this.done = false});

  final String text;

  /// "optional" word, or null for required fields.
  final String? optional;

  /// Shows a green tick once the box is answered.
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(child: _text(context)),
        const SizedBox(width: 6),
        AnimatedScale(
          scale: done ? 1 : 0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          child: const Icon(Icons.check_circle, size: 18, color: Color(0xFF2E7D32)),
        ),
      ],
    );
  }

  Widget _text(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        children: [
          if (optional != null)
            TextSpan(
              text: '  ($optional)',
              style: TextStyle(fontWeight: FontWeight.w400, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

/// "4 of 9 done" with a bar that fills up, under the title.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final complete = value >= 1;
    final color = complete ? const Color(0xFF2E7D32) : Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Icon(
                  complete ? Icons.check_circle : Icons.edit_note,
                  key: ValueKey(complete),
                  size: 18,
                  color: color,
                ),
              ),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: value),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Letter language: [English] [اردو]" at the top of the form.
class _LetterLanguagePicker extends StatelessWidget {
  const _LetterLanguagePicker({
    required this.strings,
    required this.value,
    required this.languages,
    required this.onChanged,
  });

  final AppStrings strings;
  final String value;
  final List<String> languages;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(strings.letterLanguage, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(minimumSize: const Size(0, 54)),
          segments: [
            for (final lang in languages)
              ButtonSegment(
                value: lang,
                label: Text(
                  lang == 'ur' ? 'اردو' : 'English',
                  style: TextStyle(fontSize: 18, fontFamily: fontFor(lang)),
                ),
              ),
          ],
          selected: {value},
          onSelectionChanged: (set) => onChanged(set.first),
        ),
        if (value == 'ur') ...[
          const SizedBox(height: 8),
          Text(strings.urduTypingTip, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
        ],
      ],
    );
  }
}

/// Small amber box above the form: "This is only a template..."
class _TemplateNote extends StatelessWidget {
  const _TemplateNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFFE65100), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14, color: Color(0xFF5D4037))),
          ),
        ],
      ),
    );
  }
}
