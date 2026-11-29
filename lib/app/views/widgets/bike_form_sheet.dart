import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import 'package:get/get.dart';

import '../../constants.dart';
import '../../controllers/bike_controller.dart';
import '../../models/bike.dart';
import '../../design_system/components/app_settings_section.dart';
import '../../design_system/components/app_surface.dart';
import '../../design_system/theme/app_palette.dart';
import '../../design_system/tokens/app_metrics.dart';
import 'app_dropdown_form_field.dart';

class BikeFormSheet extends StatefulWidget {
  const BikeFormSheet({super.key, this.bike});

  final Bike? bike;

  @override
  State<BikeFormSheet> createState() => _BikeFormSheetState();
}

class _BikeFormSheetState extends State<BikeFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _manufacturerController;
  late final TextEditingController _modelController;
  late final TextEditingController _yearController;

  DistanceUnit _distanceUnit = DistanceUnit.km;
  FuelUnit _fuelUnit = FuelUnit.liters;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.bike?.name ?? '');
    _manufacturerController = TextEditingController(
      text: widget.bike?.manufacturer ?? '',
    );
    _modelController = TextEditingController(text: widget.bike?.model ?? '');
    _yearController = TextEditingController(
      text: widget.bike?.year?.toString() ?? '',
    );

    _distanceUnit = widget.bike?.distanceUnit ?? DistanceUnit.km;
    _fuelUnit = widget.bike?.fuelUnit ?? FuelUnit.liters;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bikeController = Get.find<BikeController>();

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
                  title: widget.bike == null ? 'Add Bike' : 'Edit Bike',
                  icon: Icons.two_wheeler_rounded,
                  surface: appPaletteOf(context).accentSurface,
                  foreground: appPaletteOf(context).accentForeground,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppSettingsSection(
                  title: 'Bike Details',
                  icon: Icons.two_wheeler_rounded,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(labelText: 'Bike Name'.tx),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Required'.tx
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _manufacturerController,
                      decoration: InputDecoration(labelText: 'Manufacturer'.tx),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Required'.tx
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _modelController,
                      decoration: InputDecoration(labelText: 'Model'.tx),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Required'.tx
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Year (optional)'.tx,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSettingsSection(
                  title: 'Unit Preferences',
                  icon: Icons.straighten_rounded,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppDropdownFormField<DistanceUnit>(
                            initialValue: _distanceUnit,
                            decoration: InputDecoration(
                              labelText: 'Distance'.tx,
                            ),
                            items: DistanceUnit.values
                                .map(
                                  (unit) => DropdownMenuItem(
                                    value: unit,
                                    child: TrText(unit.name.toUpperCase()),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _distanceUnit = value);
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppDropdownFormField<FuelUnit>(
                            initialValue: _fuelUnit,
                            decoration: InputDecoration(labelText: 'Fuel'.tx),
                            items: FuelUnit.values
                                .map(
                                  (unit) => DropdownMenuItem(
                                    value: unit,
                                    child: TrText(unit.name.toUpperCase()),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _fuelUnit = value);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppSettingsSection(
                  title: 'Actions',
                  icon: Icons.check_rounded,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) {
                            return;
                          }

                          final year = int.tryParse(
                            _yearController.text.trim(),
                          );

                          if (widget.bike == null) {
                            await bikeController.addBike(
                              name: _nameController.text.trim(),
                              manufacturer: _manufacturerController.text.trim(),
                              model: _modelController.text.trim(),
                              year: year,
                              distanceUnit: _distanceUnit,
                              fuelUnit: _fuelUnit,
                            );
                          } else {
                            await bikeController.updateBike(
                              widget.bike!.copyWith(
                                name: _nameController.text.trim(),
                                manufacturer: _manufacturerController.text
                                    .trim(),
                                model: _modelController.text.trim(),
                                year: year,
                                clearYear: year == null,
                                distanceUnit: _distanceUnit,
                                fuelUnit: _fuelUnit,
                              ),
                            );
                          }

                          if (!context.mounted) return;
                          Navigator.of(context).pop();
                        },
                        child: TrText(
                          widget.bike == null ? 'Save Bike' : 'Update Bike',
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
}
