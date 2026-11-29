import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import 'package:get/get.dart';

import '../../constants.dart';
import '../../controllers/bike_controller.dart';
import '../../controllers/maintenance_controller.dart';
import '../../models/maintenance_entry.dart';
import '../../design_system/components/app_settings_section.dart';
import '../../design_system/components/app_surface.dart';
import '../../design_system/theme/app_palette.dart';
import '../../design_system/tokens/app_metrics.dart';
import 'app_dropdown_form_field.dart';

class MaintenanceFormSheet extends StatefulWidget {
  const MaintenanceFormSheet({super.key, this.entry});

  final MaintenanceEntry? entry;

  @override
  State<MaintenanceFormSheet> createState() => _MaintenanceFormSheetState();
}

class _MaintenanceFormSheetState extends State<MaintenanceFormSheet> {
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

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MaintenanceController>();
    final bikeController = Get.find<BikeController>();
    final distanceUnit = _distanceUnitLabel(
      bikeController.activeBike?.distanceUnit,
    );

    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.screenPadding,
          right: AppSpacing.screenPadding,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppPageHeader(
                  title: widget.entry == null
                      ? 'Add Maintenance'
                      : 'Edit Maintenance',
                  icon: Icons.build_rounded,
                  surface: appPaletteOf(context).maintenanceSurface,
                  foreground: appPaletteOf(context).maintenanceForeground,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppSettingsSection(
                  title: 'Service Details',
                  icon: Icons.build_rounded,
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
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _customTypeController,
                        decoration: InputDecoration(
                          labelText: 'Custom Type'.tx,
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
                const SizedBox(height: AppSpacing.sm),
                AppSettingsSection(
                  title: 'Schedule & Notes',
                  icon: Icons.event_note_rounded,
                  children: [
                    TextFormField(
                      controller: _odometerController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Odometer'.tx,
                        suffixText: distanceUnit,
                      ),
                      validator: (value) =>
                          (double.tryParse(value ?? '') == null)
                          ? 'Invalid'.tx
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _nextDueController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Next Due Odometer'.tx,
                        suffixText: distanceUnit,
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) {
                          return null;
                        }
                        return double.tryParse(text) == null
                            ? 'Invalid'.tx
                            : null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _notesController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: InputDecoration(labelText: 'Notes'.tx),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppSettingsSection(
                  title: 'Date & Actions',
                  icon: Icons.event_rounded,
                  children: [
                    Row(
                      children: [
                        const TrText('Date:'),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TrText(
                            MaterialLocalizations.of(
                              context,
                            ).formatMediumDate(_date),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _date,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now().add(
                                const Duration(days: 1),
                              ),
                            );
                            if (picked != null) {
                              setState(() => _date = picked);
                            }
                          },
                          child: const TrText('Pick Date'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) {
                            return;
                          }

                          final customType = _type == MaintenanceType.custom
                              ? _customTypeController.text.trim()
                              : null;
                          final odometer = double.parse(
                            _odometerController.text.trim(),
                          );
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
                        },
                        child: TrText(
                          widget.entry == null
                              ? 'Save Maintenance'
                              : 'Update Maintenance',
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const TrText('Close'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _distanceUnitLabel(DistanceUnit? unit) {
    return unit == DistanceUnit.miles ? 'MILES' : 'KM';
  }
}
