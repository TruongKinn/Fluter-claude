import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../generated/locale_keys.g.dart';
import '../../../../theme/app_theme.dart';

class FormSheetField {
  const FormSheetField(
    this.label, {
    this.initial = '',
    this.maxLines = 1,
    this.obscure = false,
  });

  final String label;
  final String initial;
  final int maxLines;
  final bool obscure;
}

/// Returns the entered values in field order, or null when dismissed.
Future<List<String>?> showFormSheet(
  BuildContext context, {
  required String title,
  required List<FormSheetField> fields,
}) =>
    showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FormSheet(title: title, fields: fields),
    );

class _FormSheet extends StatefulWidget {
  const _FormSheet({required this.title, required this.fields});

  final String title;
  final List<FormSheetField> fields;

  @override
  State<_FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<_FormSheet> {
  late final List<TextEditingController> _controllers = [
    for (final field in widget.fields)
      TextEditingController(text: field.initial),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        24,
        16,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: AppTheme.title20),
          for (var i = 0; i < widget.fields.length; i++) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _controllers[i],
              maxLines: widget.fields[i].maxLines,
              autocorrect: false,
              obscureText: widget.fields[i].obscure,
              decoration: InputDecoration(labelText: widget.fields[i].label),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              [for (final controller in _controllers) controller.text.trim()],
            ),
            child: Text(LocaleKeys.save.tr()),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(LocaleKeys.cancel.tr()),
          ),
        ],
      ),
    );
  }
}
