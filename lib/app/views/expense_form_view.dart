import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/records_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_form_page.dart';
import '../design_system/tokens/app_typography.dart';
import '../localization/localized_text.dart';
import '../models/expense.dart';
import '../utils/formatters.dart';
import 'widgets/app_dropdown_form_field.dart';

class ExpenseFormView extends StatefulWidget {
  const ExpenseFormView({super.key, this.expense});

  final Expense? expense;

  @override
  State<ExpenseFormView> createState() => _ExpenseFormViewState();
}

class _ExpenseFormViewState extends State<ExpenseFormView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<RecordsController>();
  late final _amount = TextEditingController(
    text: AppFormatters.input(widget.expense?.amount),
  );
  late final _note = TextEditingController(text: widget.expense?.note ?? '');
  late ExpenseCategory _category =
      widget.expense?.category ?? ExpenseCategory.insurance;
  late DateTime _date = widget.expense?.date ?? DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await _controller.saveExpense(
      id: widget.expense?.id,
      category: _category,
      amount: AppFormatters.parse(_amount.text)!,
      date: _date,
      note: _note.text,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await _controller.deleteExpense(widget.expense!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AppFormPage(
    title: widget.expense == null ? 'Add a cost' : 'Edit cost',
    formKey: _formKey,
    saveLabel: 'Save',
    onSave: _save,
    onDelete: widget.expense == null ? null : _delete,
    children: [
      AppFormSection(
        children: [
          AppNumberField(
            controller: _amount,
            label: 'Amount',
            suffix:
                Get.find<SettingsController>().settings.value.currencySymbol,
            style: AppTypography.metric(
              Theme.of(context).textTheme.displayMedium,
            ),
          ),
          AppDropdownFormField<ExpenseCategory>(
            initialValue: _category,
            decoration: InputDecoration(labelText: 'Spent on'.tx),
            items: [
              for (final item in ExpenseCategory.values)
                DropdownMenuItem(value: item, child: TrText(item.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _category = value);
            },
          ),
          AppFormDateField(
            date: _date,
            onChanged: (value) => setState(() => _date = value),
          ),
          TextFormField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(labelText: 'Notes'.tx),
          ),
        ],
      ),
    ],
  );
}
