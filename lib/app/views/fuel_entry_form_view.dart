import 'package:flutter/material.dart';

import '../localization/localized_text.dart';
import 'package:get/get.dart';

import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/settings_controller.dart';
import '../models/fuel_log_entry.dart';
import '../design_system/components/app_form_page.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import 'widgets/app_dropdown_form_field.dart';

class FuelEntryFormView extends StatefulWidget {
  const FuelEntryFormView({super.key, this.entry});

  final FuelLogEntry? entry;

  @override
  State<FuelEntryFormView> createState() => _FuelEntryFormViewState();
}

class _FuelEntryFormViewState extends State<FuelEntryFormView> {
  late final TextEditingController _odometerController;
  late final TextEditingController _quantityController;
  late final TextEditingController _costController;
  late final TextEditingController _stationController;
  late final TextEditingController _notesController;
  final FocusNode _stationFocusNode = FocusNode();
  bool _showOptional = false;
  FuelType? _fuelType;
  DateTime _date = DateTime.now();

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _odometerController = TextEditingController(
      text: widget.entry?.odometer.toString() ?? '',
    );
    _quantityController = TextEditingController(
      text: widget.entry?.fuelQuantity.toString() ?? '',
    );
    _costController = TextEditingController(
      text: widget.entry?.totalCost.toString() ?? '',
    );
    _stationController = TextEditingController(
      text: widget.entry?.stationName ?? '',
    );
    _notesController = TextEditingController(text: widget.entry?.notes ?? '');

    _fuelType = widget.entry?.fuelType;
    _showOptional = widget.entry != null;
    _date = widget.entry?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _odometerController.dispose();
    _quantityController.dispose();
    _costController.dispose();
    _stationController.dispose();
    _stationFocusNode.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final fuelController = Get.find<FuelController>();

    final odometer = double.parse(_odometerController.text.trim());
    final quantity = double.parse(_quantityController.text.trim());
    final cost = double.parse(_costController.text.trim());

    if (widget.entry == null) {
      await fuelController.addEntry(
        odometer: odometer,
        fuelQuantity: quantity,
        totalCost: cost,
        date: _date,
        fuelType: _fuelType,
        stationName: _stationController.text,
        notes: _notesController.text,
      );
    } else {
      await fuelController.updateEntry(
        id: widget.entry!.id,
        odometer: odometer,
        fuelQuantity: quantity,
        totalCost: cost,
        date: _date,
        fuelType: _fuelType,
        stationName: _stationController.text,
        notes: _notesController.text,
      );
    }

    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final foreground = palette.fuelForeground;
    final fuelController = Get.find<FuelController>();
    final activeBike = Get.find<BikeController>().activeBike;
    final distanceUnit = _distanceUnitLabel(activeBike?.distanceUnit);
    final fuelUnit = _fuelUnitLabel(activeBike?.fuelUnit);
    final currency = Get.find<SettingsController>()
        .settings
        .value
        .currencySymbol
        .toUpperCase();
    final stationHistory = _stationHistory(fuelController.entries);
    return AppFormPage(
      title: widget.entry == null ? 'Quick Add Fuel' : 'Edit Fuel Entry',
      formKey: _formKey,
      saveLabel: widget.entry == null ? 'Save Entry' : 'Update Entry',
      onSave: _save,
      actionColor: palette.primaryAccent,
      onActionColor: palette.onPrimaryAccent,
      children: [
        AppFormIntro(
          title: activeBike?.name ?? 'Log Refuel'.tx,
          description: activeBike == null
              ? 'Fuel'
              : '${activeBike.manufacturer} · ${activeBike.model}',
          icon: Icons.local_gas_station_rounded,
          surface: palette.fuelSurface,
          foreground: foreground,
          child: AppFormDateField(
            date: _date,
            foreground: foreground,
            onChanged: (value) => setState(() => _date = value),
          ),
        ),

        AppFormSection(
          title: 'Core Details',
          icon: Icons.local_gas_station_rounded,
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
              controller: _quantityController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Fuel Quantity'.tx,
                prefixIcon: Icon(
                  Icons.local_gas_station_rounded,
                  color: foreground,
                ),
                suffixText: fuelUnit,
              ),
              validator: (value) =>
                  (double.tryParse(value ?? '') == null) ? 'Invalid'.tx : null,
            ),
            const SizedBox(height: AppSpacing.fieldGap),
            TextFormField(
              controller: _costController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Total Cost'.tx,
                prefixIcon: Icon(Icons.payments_rounded, color: foreground),
                suffixText: currency,
              ),
              validator: (value) =>
                  (double.tryParse(value ?? '') == null) ? 'Invalid'.tx : null,
            ),
          ],
        ),
        AppFormSection(
          title: 'Optional Details',
          trailing: IconButton(
            tooltip: (_showOptional ? 'Hide Optional' : 'Show Optional').tx,
            onPressed: () => setState(() => _showOptional = !_showOptional),
            icon: AnimatedRotation(
              turns: _showOptional ? 0.5 : 0,
              duration: AppMotion.durationFor(context, AppMotion.press),
              curve: AppMotion.standardCurve,
              child: Icon(Icons.expand_more_rounded, color: foreground),
            ),
          ),
          icon: Icons.notes_rounded,
          foreground: foreground,
          children: [
            AnimatedCrossFade(
              alignment: Alignment.topCenter,
              duration: AppMotion.durationFor(context, AppMotion.standard),
              reverseDuration: AppMotion.durationFor(
                context,
                AppMotion.standard,
              ),
              sizeCurve: AppMotion.standardCurve,
              firstCurve: AppMotion.enterCurve,
              secondCurve: AppMotion.exitCurve,
              crossFadeState: _showOptional
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppDropdownFormField<FuelType?>(
                    initialValue: _fuelType,
                    decoration: InputDecoration(labelText: 'Fuel Type'.tx),
                    items: [
                      const DropdownMenuItem<FuelType?>(
                        value: null,
                        child: TrText('None'),
                      ),
                      ...FuelType.values.map(
                        (type) => DropdownMenuItem<FuelType?>(
                          value: type,
                          child: TrText(type.name.toUpperCase()),
                        ),
                      ),
                    ],
                    onChanged: (value) => setState(() => _fuelType = value),
                  ),
                  const SizedBox(height: AppSpacing.fieldGap),
                  LayoutBuilder(
                    builder: (context, fieldConstraints) =>
                        RawAutocomplete<String>(
                          textEditingController: _stationController,
                          focusNode: _stationFocusNode,
                          optionsBuilder: (textEditingValue) {
                            final query = textEditingValue.text
                                .trim()
                                .toLowerCase();
                            if (query.isEmpty) {
                              return stationHistory.take(6);
                            }

                            final startsWith = stationHistory.where(
                              (item) => item.toLowerCase().startsWith(query),
                            );
                            final contains = stationHistory.where(
                              (item) =>
                                  !item.toLowerCase().startsWith(query) &&
                                  item.toLowerCase().contains(query),
                            );
                            return [...startsWith, ...contains].take(6);
                          },
                          onSelected: (selection) =>
                              _stationController.text = selection,
                          fieldViewBuilder:
                              (
                                context,
                                textEditingController,
                                focusNode,
                                onFieldSubmitted,
                              ) {
                                return TextFormField(
                                  controller: textEditingController,
                                  focusNode: focusNode,
                                  decoration: InputDecoration(
                                    labelText: 'Station Name'.tx,
                                    prefixIcon: const Icon(Icons.search),
                                    helperText: stationHistory.isEmpty
                                        ? null
                                        : 'Suggestions from past entries',
                                  ),
                                );
                              },
                          optionsViewBuilder: (context, onSelected, options) {
                            if (options.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return Align(
                              alignment: Alignment.topLeft,
                              child: Material(
                                elevation: 0,
                                color: Color.alphaBlend(
                                  palette.primaryAccent.withValues(alpha: 0.06),
                                  palette.elevatedSurface,
                                ),
                                shadowColor: Colors.transparent,
                                surfaceTintColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.md,
                                  ),
                                  side: BorderSide(
                                    color: palette.primaryAccent.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: 220,
                                    maxWidth: fieldConstraints.maxWidth,
                                  ),
                                  child: ListView.builder(
                                    padding: AppInsets.menu,
                                    itemCount: options.length,
                                    itemBuilder: (context, index) {
                                      final option = options.elementAt(index);
                                      return ListTile(
                                        dense: true,
                                        leading: const Icon(
                                          Icons.local_gas_station_outlined,
                                          size: 18,
                                        ),
                                        title: TrText(option),
                                        onTap: () => onSelected(option),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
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
            ),
          ],
        ),
      ],
    );
  }

  String _distanceUnitLabel(DistanceUnit? unit) {
    return unit == DistanceUnit.miles ? 'MILES' : 'KM';
  }

  String _fuelUnitLabel(FuelUnit? unit) {
    return unit == FuelUnit.gallons ? 'GALLONS' : 'LITERS';
  }

  List<String> _stationHistory(List<FuelLogEntry> entries) {
    final frequency = <String, int>{};
    for (final entry in entries) {
      final station = entry.stationName?.trim() ?? '';
      if (station.isEmpty) {
        continue;
      }
      frequency[station] = (frequency[station] ?? 0) + 1;
    }

    final names = frequency.keys.toList();
    names.sort((a, b) {
      final byFrequency = (frequency[b] ?? 0).compareTo(frequency[a] ?? 0);
      if (byFrequency != 0) {
        return byFrequency;
      }
      return a.toLowerCase().compareTo(b.toLowerCase());
    });
    return names;
  }
}
