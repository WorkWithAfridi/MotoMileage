import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/records_controller.dart';
import '../design_system/components/app_form_page.dart';
import '../localization/localized_text.dart';
import '../models/bike_document.dart';
import 'widgets/app_dropdown_form_field.dart';

/// Records when a paper expires. No numbers and no scans.
class DocumentFormView extends StatefulWidget {
  const DocumentFormView({super.key, this.document});

  final BikeDocument? document;

  @override
  State<DocumentFormView> createState() => _DocumentFormViewState();
}

class _DocumentFormViewState extends State<DocumentFormView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<RecordsController>();
  late final _name = TextEditingController(
    text: widget.document?.customName ?? '',
  );
  late DocumentType _type = widget.document?.type ?? DocumentType.insurance;
  late int _lead = widget.document?.reminderDays ?? 14;
  late DateTime _expiry =
      widget.document?.expiry ??
      DateTime(
        DateTime.now().year + 1,
        DateTime.now().month,
        DateTime.now().day,
      );

  static const _leads = [7, 14, 30, 60];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await _controller.saveDocument(
      id: widget.document?.id,
      type: _type,
      customName: _name.text,
      expiry: _expiry,
      reminderDays: _lead,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await _controller.deleteDocument(widget.document!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AppFormPage(
    title: widget.document == null ? 'Add a paper' : 'Edit paper',
    formKey: _formKey,
    saveLabel: 'Save',
    onSave: _save,
    onDelete: widget.document == null ? null : _delete,
    children: [
      AppFormSection(
        title: 'When does it expire?',
        description: 'Only the date is kept. No numbers, no scans.',
        children: [
          AppDropdownFormField<DocumentType>(
            initialValue: _type,
            decoration: InputDecoration(labelText: 'Paper'.tx),
            items: [
              for (final item in DocumentType.values)
                DropdownMenuItem(value: item, child: TrText(item.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _type = value);
            },
          ),
          if (_type == DocumentType.other)
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: 'Name of the paper'.tx),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Required'.tx : null,
            ),
          AppFormDateField(
            date: _expiry,
            label: 'Expires on',
            allowFuture: true,
            onChanged: (value) => setState(() => _expiry = value),
          ),
          AppDropdownFormField<int>(
            initialValue: _lead,
            decoration: InputDecoration(labelText: 'Remind me'.tx),
            items: [
              for (final days in {..._leads, _lead}.toList()..sort())
                DropdownMenuItem(
                  value: days,
                  child: Text('@days days before'.txParams({'days': days})),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _lead = value);
            },
          ),
        ],
      ),
    ],
  );
}
