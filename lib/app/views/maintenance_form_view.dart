import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_form_page.dart';
import '../localization/localized_text.dart';
import '../models/maintenance_entry.dart';
import '../utils/formatters.dart';
import '../utils/units.dart';
import 'widgets/app_dropdown_form_field.dart';
import 'widgets/interval_fields.dart';
import 'widgets/milestone_celebration.dart';
import 'widgets/suggestion_field.dart';

/// Logs a finished service and, in the same step, how often it repeats.
class MaintenanceFormView extends StatefulWidget {
  const MaintenanceFormView({
    super.key,
    this.entry,
    this.type,
    this.customType,
  });

  final MaintenanceEntry? entry;

  /// Preselects the job when logging from its row.
  final MaintenanceType? type;
  final String? customType;

  @override
  State<MaintenanceFormView> createState() => _MaintenanceFormViewState();
}

class _MaintenanceFormViewState extends State<MaintenanceFormView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<MaintenanceController>();
  final _units = Units.of(Get.find<BikeController>().activeBike);
  final _odometer = TextEditingController();
  final _custom = TextEditingController();
  final _cost = TextEditingController();
  final _workshop = TextEditingController();
  final _parts = TextEditingController();
  final _notes = TextEditingController();
  final _interval = IntervalEditor();
  late MaintenanceType _type;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _type = entry?.type ?? widget.type ?? MaintenanceType.oilChange;
    _custom.text = entry?.customType ?? widget.customType ?? '';
    _date = entry?.date ?? DateTime.now();
    _odometer.text = AppFormatters.input(
      entry?.odometer ?? Get.find<DashboardController>().odometer,
    );
    _cost.text = AppFormatters.input(entry?.cost);
    _workshop.text = entry?.workshop ?? '';
    _parts.text = entry?.parts ?? '';
    _notes.text = entry?.notes ?? '';
    _loadInterval();
  }

  /// A job that was logged before without a plan stays that way: no preset.
  void _loadInterval() {
    final plan = _controller.scheduleFor(_type, _custom.text);
    final key = serviceKeyOf(_type, _custom.text);
    final known = _controller.entries.any((item) => item.serviceKey == key);
    _interval.load(
      plan,
      plan == null && known ? MaintenanceType.custom : _type,
      _units,
    );
  }

  @override
  void dispose() {
    for (final item in [_odometer, _custom, _cost, _workshop, _parts, _notes]) {
      item.dispose();
    }
    _interval.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final odometer = AppFormatters.parse(_odometer.text)!;
    final distance = _interval.distanceValue;
    final next = (distance ?? 0) > 0 ? odometer + distance! : null;
    await saveWithMilestones(Navigator.of(context), () async {
      await _controller.saveSchedule(
        type: _type,
        customType: _custom.text,
        intervalDistance: distance,
        intervalMonths: _interval.monthsValue,
        reminder: _interval.reminder,
        currentOdometer: odometer,
      );
      final entry = widget.entry;
      if (entry == null) {
        await _controller.addEntry(
          type: _type,
          customType: _custom.text,
          odometer: odometer,
          date: _date,
          notes: _notes.text,
          nextDueOdometer: next,
          cost: AppFormatters.parse(_cost.text),
          workshop: _workshop.text,
          parts: _parts.text,
        );
      } else {
        await _controller.updateEntry(
          id: entry.id,
          type: _type,
          customType: _custom.text,
          odometer: odometer,
          date: _date,
          notes: _notes.text,
          nextDueOdometer: next,
          cost: AppFormatters.parse(_cost.text),
          workshop: _workshop.text,
          parts: _parts.text,
        );
      }
    });
  }

  Future<void> _delete() async {
    await _controller.deleteEntry(widget.entry!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final currency =
        Get.find<SettingsController>().settings.value.currencySymbol;
    return AppFormPage(
      title: widget.entry == null ? 'Log service' : 'Edit service',
      formKey: _formKey,
      saveLabel: 'Save',
      onSave: _save,
      onDelete: widget.entry == null ? null : _delete,
      children: [
        AppFormSection(
          children: [
            AppDropdownFormField<MaintenanceType>(
              initialValue: _type,
              decoration: InputDecoration(labelText: 'What was done'.tx),
              items: [
                for (final type in MaintenanceType.values)
                  DropdownMenuItem(value: type, child: TrText(type.label)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _type = value;
                  _loadInterval();
                });
              },
            ),
            if (_type == MaintenanceType.custom)
              TextFormField(
                controller: _custom,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: 'Name of the job'.tx),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required'.tx : null,
              ),
            AppFormFieldRow(
              children: [
                AppNumberField(
                  controller: _odometer,
                  label: 'Odometer',
                  suffix: _units.distanceUnit,
                  allowZero: true,
                ),
                AppNumberField(
                  controller: _cost,
                  label: 'Cost',
                  suffix: currency,
                  required: false,
                  allowZero: true,
                ),
              ],
            ),
            AppFormDateField(
              date: _date,
              onChanged: (value) => setState(() => _date = value),
            ),
          ],
        ),
        IntervalFields(
          editor: _interval,
          units: _units,
          onChanged: () => setState(() => _interval.suggested = false),
        ),
        AppFormSection(
          title: 'Details',
          children: [
            SuggestionField(
              controller: _workshop,
              label: 'Workshop',
              suggestions: [
                for (final item in _controller.entries) ?item.workshop,
              ],
            ),
            TextFormField(
              controller: _parts,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: 'Parts used'.tx),
            ),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(labelText: 'Notes'.tx),
            ),
          ],
        ),
      ],
    );
  }
}
