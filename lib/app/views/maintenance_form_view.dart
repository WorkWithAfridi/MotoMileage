import 'package:flutter/material.dart';

import '../localization/localized_text.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../models/maintenance_entry.dart';
import '../design_system/components/app_form_page.dart';
import '../design_system/tokens/app_metrics.dart';
import 'widgets/app_dropdown_form_field.dart';

import '../design_system/theme/app_palette.dart';

class MaintenanceFormView extends StatefulWidget {
  const MaintenanceFormView({super.key, this.entry});

  final MaintenanceEntry? entry;

  @override
  State<MaintenanceFormView> createState() => _MaintenanceFormViewState();
}

class _MaintenanceFormViewState extends State<MaintenanceFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _odometerController;
  late final TextEditingController _notesController;
  late final TextEditingController _nextDueController;
  late final TextEditingController _customTypeController;

  MaintenanceType _type = MaintenanceType.oilChange;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _odometerController = TextEditingController(
      text: entry?.odometer.toString() ?? '',
    );
    _notesController = TextEditingController(text: entry?.notes ?? '');
    _nextDueController = TextEditingController(
      text: entry?.nextDueOdometer?.toString() ?? '',
    );
    _customTypeController = TextEditingController(
      text: entry?.customType ?? '',
    );
    _type = entry?.type ?? MaintenanceType.oilChange;
    _date = entry?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _odometerController.dispose();
    _notesController.dispose();
    _nextDueController.dispose();
    _customTypeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final controller = Get.find<MaintenanceController>();

    final customType = _type == MaintenanceType.custom
        ? _customTypeController.text.trim()
        : null;
    final odometer = double.parse(_odometerController.text.trim());
    final notes = _notesController.text.trim();
    final nextDueText = _nextDueController.text.trim();
    final nextDueOdometer = nextDueText.isEmpty
        ? null
        : double.parse(nextDueText);

    if (widget.entry == null) {
      await controller.addEntry(
        type: _type,
        customType: customType,
        odometer: odometer,
        date: _date,
        notes: notes,
        nextDueOdometer: nextDueOdometer,
      );
    } else {
      await controller.updateEntry(
        id: widget.entry!.id,
        type: _type,
        customType: customType,
        odometer: odometer,
        date: _date,
        notes: notes,
        nextDueOdometer: nextDueOdometer,
      );
    }

    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final foreground = palette.maintenanceForeground;
    final activeBike = Get.find<BikeController>().activeBike;
    final distanceUnit = _distanceUnitLabel(activeBike?.distanceUnit);
    return AppFormPage(
      title: widget.entry == null ? 'Add Maintenance' : 'Edit Maintenance',
      formKey: _formKey,
      saveLabel: widget.entry == null
          ? 'Save Maintenance'
          : 'Update Maintenance',
      onSave: _save,
      actionColor: palette.primaryAccent,
      onActionColor: palette.onPrimaryAccent,
      children: [
        AppFormIntro(
          title: activeBike?.name ?? 'Record Service'.tx,
          description: activeBike == null
              ? 'Maintenance'
              : '${activeBike.manufacturer} · ${activeBike.model}',
          icon: Icons.build_rounded,
          surface: palette.maintenanceSurface,
          foreground: foreground,
          child: AppFormDateField(
            date: _date,
            foreground: foreground,
            onChanged: (value) => setState(() => _date = value),
          ),
        ),

        AppFormSection(
          title: 'Service Details',
          icon: Icons.build_rounded,
          foreground: foreground,
          children: [
            AppDropdownFormField<MaintenanceType>(
              initialValue: _type,
              decoration: InputDecoration(labelText: 'Type'.tx),
              items: MaintenanceType.values
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: TrText(type.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _type = value);
              },
            ),
            if (_type == MaintenanceType.custom) ...[
              const SizedBox(height: AppSpacing.fieldGap),
              TextFormField(
                controller: _customTypeController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Custom Type'.tx,
                  prefixIcon: Icon(Icons.edit_rounded, color: foreground),
                ),
                validator: (value) {
                  if (_type != MaintenanceType.custom) {
                    return null;
                  }
                  return value == null || value.trim().isEmpty
                      ? 'Required'.tx
                      : null;
                },
              ),
            ],
          ],
        ),
        AppFormSection(
          title: 'Schedule & Notes',
          icon: Icons.event_note_rounded,
          foreground: foreground,
          children: [
            TextFormField(
              controller: _odometerController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Odometer'.tx,
                prefixIcon: Icon(Icons.speed_rounded, color: foreground),
                suffixText: distanceUnit,
              ),
              validator: (value) =>
                  (double.tryParse(value ?? '') == null) ? 'Invalid'.tx : null,
            ),
            const SizedBox(height: AppSpacing.fieldGap),
            TextFormField(
              controller: _nextDueController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Next Due Odometer'.tx,
                prefixIcon: Icon(
                  Icons.event_available_rounded,
                  color: foreground,
                ),
                suffixText: distanceUnit,
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return null;
                }
                return double.tryParse(text) == null ? 'Invalid'.tx : null;
              },
            ),
            const SizedBox(height: AppSpacing.fieldGap),
            TextFormField(
              controller: _notesController,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Notes'.tx,
                prefixIcon: Icon(Icons.notes_rounded, color: foreground),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _distanceUnitLabel(DistanceUnit? unit) {
    return unit == DistanceUnit.miles ? 'MILES' : 'KM';
  }
}
