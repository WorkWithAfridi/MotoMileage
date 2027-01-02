import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../calculations/fuel_math.dart';
import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/fuel_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_feedback.dart';
import '../design_system/components/app_form_page.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../design_system/tokens/app_typography.dart';
import '../localization/localized_text.dart';
import '../models/fuel_log_entry.dart';
import '../utils/formatters.dart';
import '../utils/units.dart';
import 'widgets/app_dropdown_form_field.dart';
import 'widgets/milestone_celebration.dart';
import 'widgets/suggestion_field.dart';

enum _Amount { quantity, price, total }

/// Log fuel: a reading and any two of quantity, price and total. Everything
/// else is carried over from the last refuel.
class FuelEntryFormView extends StatefulWidget {
  const FuelEntryFormView({super.key, this.entry});

  final FuelLogEntry? entry;

  @override
  State<FuelEntryFormView> createState() => _FuelEntryFormViewState();
}

class _FuelEntryFormViewState extends State<FuelEntryFormView> {
  final _formKey = GlobalKey<FormState>();
  final _fuel = Get.find<FuelController>();
  final _dashboard = Get.find<DashboardController>();
  final _odometer = TextEditingController();
  final _amounts = {
    for (final field in _Amount.values) field: TextEditingController(),
  };
  final _station = TextEditingController();
  final _notes = TextEditingController();

  /// The two amounts the rider set most recently. The third is worked out.
  late List<_Amount> _given;
  late bool _full;
  late bool _missed;
  late DateTime _date;
  FuelType? _fuelType;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    final last = _dashboard.latestRefuel;
    final source = entry ?? last;
    _fuelType = source?.fuelType;
    _station.text = source?.stationName ?? '';
    _full = entry?.isFullTank ?? true;
    _missed = entry?.missedPrevious ?? false;
    _date = entry?.date ?? DateTime.now();
    _amounts[_Amount.price]!.text = AppFormatters.input(source?.pricePerUnit);
    if (entry == null) {
      _given = [_Amount.price];
    } else {
      _odometer.text = AppFormatters.input(entry.odometer);
      _amounts[_Amount.quantity]!.text = AppFormatters.input(
        entry.fuelQuantity,
      );
      _amounts[_Amount.total]!.text = AppFormatters.input(entry.totalCost);
      _notes.text = entry.notes ?? '';
      _given = [_Amount.total, _Amount.quantity];
    }
  }

  @override
  void dispose() {
    for (final item in [_odometer, _station, _notes, ..._amounts.values]) {
      item.dispose();
    }
    super.dispose();
  }

  double? _value(_Amount field) => AppFormatters.parse(_amounts[field]!.text);

  void _onAmount(_Amount field) {
    final others = _given.where(
      (item) => item != field && (_value(item) ?? 0) > 0,
    );
    _given = [if ((_value(field) ?? 0) > 0) field, ...others.take(1)];
    if (_given.length == 2) {
      final missing = _Amount.values.firstWhere(
        (item) => !_given.contains(item),
      );
      final quantity = _value(_Amount.quantity) ?? 0;
      final price = _value(_Amount.price) ?? 0;
      final total = _value(_Amount.total) ?? 0;
      _amounts[missing]!.text = switch (missing) {
        _Amount.quantity => AppFormatters.input(total / price),
        _Amount.price => AppFormatters.input(total / quantity),
        _Amount.total => AppFormatters.input(quantity * price, precision: 2),
      };
    }
    setState(() {});
  }

  FuelLogEntry? get _draft {
    final odometer = AppFormatters.parse(_odometer.text);
    final quantity = _value(_Amount.quantity);
    final total = _value(_Amount.total);
    if (odometer == null || quantity == null || quantity <= 0) return null;
    return FuelLogEntry(
      id: widget.entry?.id ?? 'draft',
      bikeId: '',
      odometer: odometer,
      fuelQuantity: quantity,
      totalCost: total ?? 0,
      date: _date,
      isFullTank: _full,
      missedPrevious: _missed,
    );
  }

  List<FuelLogEntry> get _others =>
      _fuel.entries.where((entry) => entry.id != widget.entry?.id).toList();

  /// The refuel just before this one, by date.
  FuelLogEntry? get _previous {
    final earlier = FuelMath.sorted(
      _others,
    ).where((entry) => !entry.date.isAfter(_date));
    return earlier.isEmpty ? null : earlier.last;
  }

  Future<bool> _confirmOdometer() async {
    final units = Units.of(Get.find<BikeController>().activeBike);
    final original = widget.entry;
    final readings = [..._dashboard.readings];
    if (original != null) {
      readings.remove((date: original.date, odometer: original.odometer));
    }
    final problem = FuelMath.checkOdometer(
      odometer: AppFormatters.parse(_odometer.text)!,
      date: _date,
      others: readings,
    );
    if (problem == null) return true;
    return confirmAppAction(
      context,
      title: 'Check the odometer',
      message:
          (problem.tooLow
                  ? 'This is lower than @distance, recorded on @date.'
                  : 'This is a big jump next to @distance, recorded on @date.')
              .txParams({
                'distance': units.distance(problem.other.odometer),
                'date': AppFormatters.date(problem.other.date),
              }),
      confirmLabel: 'Save anyway',
      cancelLabel: 'Go back',
    );
  }

  Future<void> _save() async {
    final odometer = AppFormatters.parse(_odometer.text)!;
    final quantity = _value(_Amount.quantity)!;
    final total = _value(_Amount.total)!;
    await saveWithMilestones(Navigator.of(context), () async {
      final entry = widget.entry;
      if (entry == null) {
        await _fuel.addEntry(
          odometer: odometer,
          fuelQuantity: quantity,
          totalCost: total,
          date: _date,
          fuelType: _fuelType,
          stationName: _station.text,
          notes: _notes.text,
          isFullTank: _full,
          missedPrevious: _missed,
        );
      } else {
        await _fuel.updateEntry(
          id: entry.id,
          odometer: odometer,
          fuelQuantity: quantity,
          totalCost: total,
          date: _date,
          fuelType: _fuelType,
          stationName: _station.text,
          notes: _notes.text,
          isFullTank: _full,
          missedPrevious: _missed,
        );
      }
    });
  }

  Future<void> _delete() async {
    await _fuel.deleteEntry(widget.entry!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final units = Units.of(Get.find<BikeController>().activeBike);
    final settings = Get.find<SettingsController>().settings.value;
    final text = Theme.of(context).textTheme;
    final odometer = AppFormatters.parse(_odometer.text);
    final previous = _previous;
    final gap = odometer == null || previous == null
        ? null
        : odometer - previous.odometer;

    Widget amount(_Amount field, String label, String suffix) => AppNumberField(
      key: ValueKey('fuel-${field.name}'),
      controller: _amounts[field]!,
      label: label,
      suffix: suffix,
      onChanged: (_) => _onAmount(field),
      allowZero: field != _Amount.quantity,
      required: field != _Amount.price,
    );

    return AppFormPage(
      title: widget.entry == null ? 'Log fuel' : 'Edit refuel',
      formKey: _formKey,
      saveLabel: 'Save',
      onSave: _save,
      canSave: _confirmOdometer,
      onDelete: widget.entry == null ? null : _delete,
      children: [
        AppFormSection(
          children: [
            AppNumberField(
              key: const ValueKey('fuel-odometer'),
              controller: _odometer,
              label: 'Odometer',
              suffix: units.distanceUnit,
              style: AppTypography.metric(text.displayMedium),
              onChanged: (_) => setState(() {}),
              helper: gap != null && gap > 0
                  ? '+@distance since the last refuel'.txParams({
                      'distance': units.distance(gap),
                    })
                  : previous == null
                  ? 'The first refuel sets the starting point.'.tx
                  : 'Last refuel was at @distance'.txParams({
                      'distance': units.distance(previous.odometer),
                    }),
            ),
            AppFormFieldRow(
              // The price carries the longer unit.
              flex: const [2, 3],
              children: [
                amount(_Amount.quantity, 'Quantity', units.fuelUnit),
                amount(
                  _Amount.price,
                  'Price',
                  '${settings.currencySymbol}/${units.fuelUnit}',
                ),
              ],
            ),
            amount(_Amount.total, 'Total cost', settings.currencySymbol),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                PaperChip(
                  label: 'Full tank',
                  selected: _full,
                  onSelected: () => setState(() => _full = true),
                ),
                PaperChip(
                  label: 'Partial',
                  selected: !_full,
                  onSelected: () => setState(() => _full = false),
                ),
                PaperChip(
                  label: 'Missed one',
                  selected: _missed,
                  onSelected: () => setState(() => _missed = !_missed),
                ),
              ],
            ),
            _MileagePreview(draft: _draft, others: _others, units: units),
          ],
        ),
        AppFormSection(
          title: 'Details',
          children: [
            AppFormDateField(
              date: _date,
              onChanged: (value) => setState(() => _date = value),
            ),
            SuggestionField(
              controller: _station,
              label: 'Station Name',
              suggestions: [
                for (final entry in _fuel.entriesNewestFirst)
                  ?entry.stationName,
              ],
            ),
            AppDropdownFormField<FuelType?>(
              initialValue: _fuelType,
              decoration: InputDecoration(labelText: 'Fuel Type'.tx),
              items: [
                const DropdownMenuItem<FuelType?>(
                  value: null,
                  child: TrText('None'),
                ),
                for (final type in FuelType.values)
                  DropdownMenuItem<FuelType?>(
                    value: type,
                    child: TrText(type.name.toUpperCase()),
                  ),
              ],
              onChanged: (value) => setState(() => _fuelType = value),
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

/// What this refuel will show once saved, or why it cannot show a figure.
class _MileagePreview extends StatelessWidget {
  const _MileagePreview({
    required this.draft,
    required this.others,
    required this.units,
  });

  final FuelLogEntry? draft;
  final List<FuelLogEntry> others;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = appPaletteOf(context);
    final entry = draft;
    final usual = FuelMath.averageMileage(FuelMath.segments(others));
    String? figure;
    String message;
    if (entry == null) {
      message = 'Enter the odometer and the fuel to see your mileage.'.tx;
    } else if (!entry.isFullTank) {
      message = 'Mileage shows after the next full tank.'.tx;
    } else {
      final segment = FuelMath.segments([
        ...others,
        entry,
      ]).where((item) => item.entry.id == entry.id);
      if (segment.isEmpty) {
        message = entry.missedPrevious
            ? 'Counting starts again from this full tank.'.tx
            : 'Mileage needs an earlier full tank to compare with.'.tx;
      } else {
        figure = units.mileage(segment.first.mileage);
        message = usual == null
            ? 'Your first measured tank.'.tx
            : 'Usually @mileage'.txParams({'mileage': units.mileage(usual)});
      }
    }
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (figure != null)
            Text(figure, style: AppTypography.metric(text.headlineMedium)),
          Text(
            message,
            style: text.bodyMedium?.copyWith(color: palette.secondaryText),
          ),
        ],
      ),
    );
  }
}
