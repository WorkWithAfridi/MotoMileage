import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../calculations/fuel_math.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/records_controller.dart';
import '../design_system/components/app_feedback.dart';
import '../design_system/components/app_form_page.dart';
import '../design_system/tokens/app_typography.dart';
import '../localization/localized_text.dart';
import '../models/bike_note.dart';
import '../utils/formatters.dart';
import '../utils/units.dart';
import 'widgets/milestone_celebration.dart';

/// A note, or with [reading] a quick odometer check-in.
class NoteFormView extends StatefulWidget {
  const NoteFormView({super.key, this.note, this.reading = false});

  final BikeNote? note;
  final bool reading;

  @override
  State<NoteFormView> createState() => _NoteFormViewState();
}

class _NoteFormViewState extends State<NoteFormView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<RecordsController>();
  final _dashboard = Get.find<DashboardController>();
  final _units = Units.of(Get.find<BikeController>().activeBike);
  late final _text = TextEditingController(text: widget.note?.text ?? '');
  late final _odometer = TextEditingController(
    text: AppFormatters.input(widget.note?.odometer),
  );
  late DateTime _date = widget.note?.date ?? DateTime.now();

  bool get _readingFirst =>
      widget.reading ||
      (widget.note?.odometer != null && widget.note?.text == null);

  @override
  void dispose() {
    _text.dispose();
    _odometer.dispose();
    super.dispose();
  }

  Future<bool> _confirmOdometer() async {
    final value = AppFormatters.parse(_odometer.text);
    if (value == null) return true;
    final original = widget.note;
    final readings = [..._dashboard.readings];
    if (original?.odometer != null) {
      readings.remove((date: original!.date, odometer: original.odometer!));
    }
    final problem = FuelMath.checkOdometer(
      odometer: value,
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
                'distance': _units.distance(problem.other.odometer),
                'date': AppFormatters.date(problem.other.date),
              }),
      confirmLabel: 'Save anyway',
      cancelLabel: 'Go back',
    );
  }

  Future<void> _save() => saveWithMilestones(
    Navigator.of(context),
    () => _controller.saveNote(
      id: widget.note?.id,
      date: _date,
      text: _text.text,
      odometer: AppFormatters.parse(_odometer.text),
    ),
  );

  Future<void> _delete() async {
    await _controller.deleteNote(widget.note!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final last = _dashboard.odometer;
    final odometer = AppNumberField(
      controller: _odometer,
      label: 'Odometer',
      suffix: _units.distanceUnit,
      required: _readingFirst,
      autofocus: widget.reading,
      style: _readingFirst
          ? AppTypography.metric(Theme.of(context).textTheme.displayMedium)
          : null,
      helper: last == null
          ? null
          : 'Last reading was @distance'.txParams({
              'distance': _units.distance(last),
            }),
    );
    final note = TextFormField(
      controller: _text,
      minLines: _readingFirst ? 1 : 4,
      maxLines: 8,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: 'Note'.tx),
      validator: (value) =>
          !_readingFirst && (value ?? '').trim().isEmpty ? 'Required'.tx : null,
    );
    return AppFormPage(
      title: widget.note != null
          ? 'Edit note'
          : _readingFirst
          ? 'Odometer reading'
          : 'Add a note',
      formKey: _formKey,
      saveLabel: 'Save',
      onSave: _save,
      canSave: _confirmOdometer,
      onDelete: widget.note == null ? null : _delete,
      children: [
        AppFormSection(
          children: [
            if (_readingFirst) ...[odometer, note] else ...[note, odometer],
            AppFormDateField(
              date: _date,
              onChanged: (value) => setState(() => _date = value),
            ),
          ],
        ),
      ],
    );
  }
}
