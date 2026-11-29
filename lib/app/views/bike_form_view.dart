import 'package:flutter/material.dart';

import '../localization/localized_text.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../models/bike.dart';
import '../design_system/components/app_form_page.dart';
import '../design_system/tokens/app_metrics.dart';
import 'widgets/app_dropdown_form_field.dart';
import '../design_system/theme/app_palette.dart';

class BikeFormView extends StatefulWidget {
  const BikeFormView({super.key, this.bike});

  final Bike? bike;

  @override
  State<BikeFormView> createState() => _BikeFormViewState();
}

class _BikeFormViewState extends State<BikeFormView> {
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

  Future<void> _save() async {
    final bikeController = Get.find<BikeController>();

    final year = int.tryParse(_yearController.text.trim());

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
          manufacturer: _manufacturerController.text.trim(),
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
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final foreground = palette.accentForeground;
    return AppFormPage(
      title: widget.bike == null ? 'Add Bike' : 'Edit Bike',
      formKey: _formKey,
      saveLabel: widget.bike == null ? 'Save Bike' : 'Update Bike',
      onSave: _save,
      actionColor: palette.primaryAccent,
      onActionColor: Theme.of(context).colorScheme.onPrimary,
      children: [
        AppFormIntro(
          title: widget.bike?.name ?? 'Your next ride'.tx,
          description: 'Bike details and unit preferences',
          icon: Icons.two_wheeler_rounded,
          surface: palette.accentSurface,
          foreground: foreground,
        ),

        AppFormSection(
          title: 'Bike Details',
          icon: Icons.two_wheeler_rounded,
          foreground: foreground,
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Bike Name'.tx,
                prefixIcon: Icon(Icons.two_wheeler_rounded, color: foreground),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Required'.tx
                  : null,
            ),
            const SizedBox(height: AppSpacing.fieldGap),
            TextFormField(
              controller: _manufacturerController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Manufacturer'.tx,
                prefixIcon: Icon(Icons.factory_rounded, color: foreground),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Required'.tx
                  : null,
            ),
            const SizedBox(height: AppSpacing.fieldGap),
            TextFormField(
              controller: _modelController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Model'.tx,
                prefixIcon: Icon(Icons.motorcycle_rounded, color: foreground),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Required'.tx
                  : null,
            ),
            const SizedBox(height: AppSpacing.fieldGap),
            TextFormField(
              controller: _yearController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Year (optional)'.tx,
                prefixIcon: Icon(Icons.event_rounded, color: foreground),
              ),
            ),
          ],
        ),
        AppFormSection(
          title: 'Unit Preferences',
          icon: Icons.straighten_rounded,
          foreground: foreground,
          children: [
            AppFormFieldRow(
              children: [
                AppDropdownFormField<DistanceUnit>(
                  initialValue: _distanceUnit,
                  decoration: InputDecoration(labelText: 'Distance'.tx),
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
                AppDropdownFormField<FuelUnit>(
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
              ],
            ),
          ],
        ),
      ],
    );
  }
}
