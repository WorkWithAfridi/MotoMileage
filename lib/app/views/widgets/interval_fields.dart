import 'package:flutter/material.dart';

import '../../calculations/service_plan.dart';
import '../../constants.dart';
import '../../design_system/components/app_form_page.dart';
import '../../localization/localized_text.dart';
import '../../models/service_schedule.dart';
import '../../utils/formatters.dart';
import '../../utils/units.dart';

/// "Repeat every … km or … months", shared by the service form and the
/// schedule form.
class IntervalEditor {
  final distance = TextEditingController();
  final months = TextEditingController();
  bool reminder = true;

  /// True while the fields hold a preset the rider has not confirmed.
  bool suggested = false;

  void load(ServiceSchedule? plan, MaintenanceType type, Units units) {
    suggested = false;
    if (plan != null) {
      distance.text = AppFormatters.input(plan.intervalDistance);
      months.text = plan.intervalMonths?.toString() ?? '';
      reminder = plan.reminder;
      return;
    }
    final preset = ServicePlan.preset(type);
    distance.text = AppFormatters.input(
      preset.kilometres == null
          ? null
          : units.fromKilometres(preset.kilometres!),
    );
    months.text = preset.months?.toString() ?? '';
    reminder = true;
    suggested = distance.text.isNotEmpty || months.text.isNotEmpty;
  }

  double? get distanceValue => AppFormatters.parse(distance.text);
  int? get monthsValue => AppFormatters.parse(months.text)?.round();

  void dispose() {
    distance.dispose();
    months.dispose();
  }
}

class IntervalFields extends StatelessWidget {
  const IntervalFields({
    super.key,
    required this.editor,
    required this.units,
    required this.onChanged,
  });

  final IntervalEditor editor;
  final Units units;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => AppFormSection(
    title: 'Repeat every',
    description: editor.suggested
        ? 'A common starting point. Your manual knows better.'
        : 'Whichever comes first. Leave both empty for a one-off.',
    children: [
      AppFormFieldRow(
        children: [
          AppNumberField(
            key: const ValueKey('interval-distance'),
            controller: editor.distance,
            label: 'Distance',
            suffix: units.distanceUnit,
            required: false,
            onChanged: (_) => onChanged(),
          ),
          AppNumberField(
            key: const ValueKey('interval-months'),
            controller: editor.months,
            label: 'Months',
            required: false,
            onChanged: (_) => onChanged(),
          ),
        ],
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const TrText('Remind me about this'),
        value: editor.reminder,
        onChanged: (value) {
          editor.reminder = value;
          onChanged();
        },
      ),
    ],
  );
}
