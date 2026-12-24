import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../generated/locale_keys.g.dart';

class FormDialogField {
  const FormDialogField(this.label, {this.initial = '', this.maxLines = 1, this.obscure = false});

  final String label;
  final String initial;
  final int maxLines;
  final bool obscure;
}

/// Returns the entered values in field order, or null when cancelled.
class FormDialog extends StatefulWidget {
  const FormDialog({super.key, required this.title, required this.fields});

  final String title;
  final List<FormDialogField> fields;

  @override
  State<FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<FormDialog> {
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
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.fields.length; i++)
              TextField(
                controller: _controllers[i],
                maxLines: widget.fields[i].maxLines,
                autocorrect: false,
                obscureText: widget.fields[i].obscure,
                decoration: InputDecoration(labelText: widget.fields[i].label),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(LocaleKeys.cancel.tr()),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            [for (final controller in _controllers) controller.text.trim()],
          ),
          child: Text(LocaleKeys.ok.tr()),
        ),
      ],
    );
  }
}
