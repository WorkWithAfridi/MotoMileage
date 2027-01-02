import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/records_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_form_page.dart';
import '../localization/localized_text.dart';
import '../models/bike.dart';
import '../utils/formatters.dart';
import '../utils/units.dart';
import 'widgets/app_dropdown_form_field.dart';

class BikeFormView extends StatefulWidget {
  const BikeFormView({super.key, this.bike});

  final Bike? bike;

  @override
  State<BikeFormView> createState() => _BikeFormViewState();
}

class _BikeFormViewState extends State<BikeFormView> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.bike?.name ?? '');
  late final _manufacturer = TextEditingController(
    text: widget.bike?.manufacturer ?? '',
  );
  late final _model = TextEditingController(text: widget.bike?.model ?? '');
  late final _year = TextEditingController(
    text: widget.bike?.year?.toString() ?? '',
  );
  late final _tank = TextEditingController(
    text: AppFormatters.input(widget.bike?.tankCapacity),
  );
  late final _price = TextEditingController(
    text: AppFormatters.input(widget.bike?.purchasePrice),
  );
  final _odometer = TextEditingController();
  late DateTime? _purchased = widget.bike?.purchaseDate;

  final _settings = Get.find<SettingsController>().settings.value;
  late DistanceUnit _distanceUnit =
      widget.bike?.distanceUnit ?? _settings.defaultDistanceUnit;
  late FuelUnit _fuelUnit = widget.bike?.fuelUnit ?? _settings.defaultFuelUnit;

  @override
  void dispose() {
    for (final item in [
      _name,
      _manufacturer,
      _model,
      _year,
      _tank,
      _price,
      _odometer,
    ]) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final controller = Get.find<BikeController>();
    final year = int.tryParse(_year.text.trim());
    final tank = AppFormatters.parse(_tank.text);
    final price = AppFormatters.parse(_price.text);
    final bike = widget.bike;
    if (bike == null) {
      final id = await controller.addBike(
        name: _name.text.trim(),
        manufacturer: _manufacturer.text.trim(),
        model: _model.text.trim(),
        year: year,
        distanceUnit: _distanceUnit,
        fuelUnit: _fuelUnit,
        tankCapacity: tank,
        purchaseDate: _purchased,
        purchasePrice: price,
      );
      final odometer = AppFormatters.parse(_odometer.text);
      if (odometer != null) {
        await Get.find<RecordsController>().startRecord(id, odometer);
      }
    } else {
      await controller.updateBike(
        bike.copyWith(
          name: _name.text.trim(),
          manufacturer: _manufacturer.text.trim(),
          model: _model.text.trim(),
          year: year,
          clearYear: year == null,
          distanceUnit: _distanceUnit,
          fuelUnit: _fuelUnit,
          tankCapacity: tank,
          clearTankCapacity: tank == null,
          purchaseDate: _purchased,
          purchasePrice: price,
          clearPurchasePrice: price == null,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    bool required = true,
    TextInputType? keyboard,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboard,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(labelText: label.tx),
    validator: (value) =>
        required && (value ?? '').trim().isEmpty ? 'Required'.tx : null,
  );

  @override
  Widget build(BuildContext context) {
    final units = Units(
      distanceUnitKind: _distanceUnit,
      fuelUnitKind: _fuelUnit,
    );
    return AppFormPage(
      title: widget.bike == null ? 'Add Bike' : 'Edit Bike',
      formKey: _formKey,
      saveLabel: widget.bike == null ? 'Save Bike' : 'Update Bike',
      onSave: _save,
      children: [
        AppFormSection(
          children: [
            _text(_name, 'Bike Name'),
            AppFormFieldRow(
              children: [
                _text(_manufacturer, 'Manufacturer'),
                _text(_model, 'Model'),
              ],
            ),
            if (widget.bike == null)
              AppNumberField(
                key: const ValueKey('bike-odometer'),
                controller: _odometer,
                label: 'Odometer',
                suffix: units.distanceUnit,
                required: false,
                helper: 'What it says now. Your record starts here.'.tx,
              ),
            AppNumberField(
              controller: _tank,
              label: 'Tank size',
              suffix: units.fuelUnit,
              required: false,
              helper: 'Lets the app estimate how far the tank will go.'.tx,
            ),
          ],
        ),
        AppFormSection(
          title: 'Units',
          children: [
            AppFormFieldRow(
              children: [
                AppDropdownFormField<DistanceUnit>(
                  initialValue: _distanceUnit,
                  decoration: InputDecoration(labelText: 'Distance'.tx),
                  items: [
                    for (final unit in DistanceUnit.values)
                      DropdownMenuItem(
                        value: unit,
                        child: TrText(unit.name.toUpperCase()),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _distanceUnit = value);
                  },
                ),
                AppDropdownFormField<FuelUnit>(
                  initialValue: _fuelUnit,
                  decoration: InputDecoration(labelText: 'Fuel'.tx),
                  items: [
                    for (final unit in FuelUnit.values)
                      DropdownMenuItem(
                        value: unit,
                        child: TrText(unit.name.toUpperCase()),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _fuelUnit = value);
                  },
                ),
              ],
            ),
          ],
        ),
        AppFormSection(
          title: 'Optional Details',
          children: [
            _text(
              _year,
              'Year (optional)',
              required: false,
              keyboard: TextInputType.number,
            ),
            AppFormDateField(
              date: _purchased,
              label: 'Bought on',
              onChanged: (value) => setState(() => _purchased = value),
            ),
            AppNumberField(
              controller: _price,
              label: 'Price paid',
              suffix: _settings.currencySymbol,
              required: false,
              allowZero: true,
            ),
          ],
        ),
      ],
    );
  }
}
