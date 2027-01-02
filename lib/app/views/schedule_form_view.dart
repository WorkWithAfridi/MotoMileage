import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../calculations/service_plan.dart';
import '../constants.dart';
import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/maintenance_controller.dart';
import '../design_system/components/app_form_page.dart';
import '../localization/localized_text.dart';
import '../utils/units.dart';
import 'widgets/app_dropdown_form_field.dart';
import 'widgets/interval_fields.dart';

/// Plans a recurring job without logging one.
class ScheduleFormView extends StatefulWidget {
  const ScheduleFormView({super.key, this.status});

  final ServiceStatus? status;

  @override
  State<ScheduleFormView> createState() => _ScheduleFormViewState();
}

class _ScheduleFormViewState extends State<ScheduleFormView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<MaintenanceController>();
  final _units = Units.of(Get.find<BikeController>().activeBike);
  final _custom = TextEditingController();
  final _interval = IntervalEditor();
  late MaintenanceType _type;

  bool get _locked => widget.status != null;

  @override
  void initState() {
    super.initState();
    _type =
        widget.status?.type ??
        MaintenanceType.values.firstWhere(
          (type) => _controller.scheduleFor(type, null) == null,
          orElse: () => MaintenanceType.custom,
        );
    _custom.text = widget.status?.customType ?? '';
    _interval.load(_controller.scheduleFor(_type, _custom.text), _type, _units);
  }

  @override
  void dispose() {
    _custom.dispose();
    _interval.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await _controller.saveSchedule(
      type: _type,
      customType: _custom.text,
      intervalDistance: _interval.distanceValue,
      intervalMonths: _interval.monthsValue,
      reminder: _interval.reminder,
      currentOdometer: Get.find<DashboardController>().odometer,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await _controller.deleteSchedule(widget.status!.key);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AppFormPage(
    title: _locked ? 'Edit schedule' : 'Plan a service',
    formKey: _formKey,
    saveLabel: 'Save',
    onSave: _save,
    onDelete: widget.status?.schedule == null ? null : _delete,
    children: [
      AppFormSection(
        children: [
          if (_locked)
            Text(
              widget.status!.title.tx,
              style: Theme.of(context).textTheme.headlineMedium,
            )
          else ...[
            AppDropdownFormField<MaintenanceType>(
              initialValue: _type,
              decoration: InputDecoration(labelText: 'Job'.tx),
              items: [
                for (final type in MaintenanceType.values)
                  DropdownMenuItem(value: type, child: TrText(type.label)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _type = value;
                  _interval.load(
                    _controller.scheduleFor(value, _custom.text),
                    value,
                    _units,
                  );
                });
              },
            ),
            if (_type == MaintenanceType.custom)
              TextFormField(
                controller: _custom,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: 'Name of the job'.tx),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Required'.tx : null,
              ),
          ],
        ],
      ),
      IntervalFields(
        editor: _interval,
        units: _units,
        onChanged: () => setState(() => _interval.suggested = false),
      ),
    ],
  );
}
