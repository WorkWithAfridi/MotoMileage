import 'package:flutter/material.dart';

import '../../design_system/components/app_anchored_popup.dart';
import '../../design_system/components/app_paper.dart';
import '../../design_system/tokens/app_metrics.dart';
import '../../localization/localized_text.dart';
import '../expense_form_view.dart';
import '../fuel_entry_form_view.dart';
import '../maintenance_form_view.dart';
import '../note_form_view.dart';
import 'app_routes.dart';

/// The round "+": a short list of everything that can be logged.
class AddRecordButton extends StatefulWidget {
  const AddRecordButton({super.key});

  @override
  State<AddRecordButton> createState() => _AddRecordButtonState();
}

class _AddRecordButtonState extends State<AddRecordButton> {
  final _anchor = GlobalKey();

  static const _options = <(IconData, String, Widget)>[
    (Icons.local_gas_station_outlined, 'Fuel', FuelEntryFormView()),
    (Icons.build_outlined, 'Service', MaintenanceFormView()),
    (Icons.payments_outlined, 'Cost', ExpenseFormView()),
    (Icons.speed_outlined, 'Odometer reading', NoteFormView(reading: true)),
    (Icons.notes_rounded, 'Note', NoteFormView()),
  ];

  Future<void> _open() async {
    final page = await showAppAnchoredPopup<Widget>(
      context: context,
      anchorKey: _anchor,
      title: 'Add to the log',
      preferredWidth: 280,
      popupKey: const ValueKey('add-record-popup'),
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: AppInsets.menu,
        children: [
          for (final (icon, label, page) in _options)
            ListTile(
              leading: Icon(icon),
              title: TrText(label),
              onTap: () => Navigator.of(context).pop(page),
            ),
        ],
      ),
    );
    if (page != null && mounted) await openPage<void>(context, page);
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: _anchor,
    child: PaperCircleButton(
      icon: Icons.add_rounded,
      tooltip: 'Add to the log',
      onPressed: _open,
    ),
  );
}
