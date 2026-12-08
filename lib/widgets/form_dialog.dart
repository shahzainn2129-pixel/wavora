import 'package:flutter/material.dart';

import '../core/theme.dart';

class FormSpec {
  const FormSpec(this.label, this.initial, this.validator, {this.secret = false});
  final String label, initial;
  final String? Function(String?) validator;
  final bool secret;
}

/// Returns the field values, or null when cancelled.
Future<List<String>?> showFormDialog(BuildContext context, String title, List<FormSpec> fields) =>
    showDialog<List<String>>(context: context, builder: (_) => _FormDialog(title, fields));

class _FormDialog extends StatefulWidget {
  const _FormDialog(this.title, this.fields);
  final String title;
  final List<FormSpec> fields;

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  final _form = GlobalKey<FormState>();
  late final _controllers = [for (final f in widget.fields) TextEditingController(text: f.initial)];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < widget.fields.length; i++)
              TextFormField(
                controller: _controllers[i],
                obscureText: widget.fields[i].secret,
                enableSuggestions: !widget.fields[i].secret,
                autocorrect: false,
                validator: widget.fields[i].validator,
                decoration: InputDecoration(labelText: widget.fields[i].label),
              ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.pop(context, [for (final c in _controllers) c.text]);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
