import 'package:flutter/material.dart';

import '../../controllers/bike_controller.dart';
import '../bike_form_view.dart';
import 'app_routes.dart';
import '../../design_system/components/app_anchored_popup.dart';
import '../../design_system/components/app_feedback.dart';
import '../../models/bike.dart';
import '../../localization/localized_text.dart';
import '../../design_system/theme/app_palette.dart' show appPaletteOf;
import '../../design_system/tokens/app_metrics.dart';

/// Shared bike-switching menu used by the home header and the shell app bar.
///
/// Returns the selected bike id, or `null` when dismissed. Does not mutate
/// state; callers decide what to do with the result.
Future<String?> showBikeSelectorMenu({
  required BuildContext context,
  required GlobalKey anchorKey,
  required BikeController bikeController,
  required String? activeBikeId,
}) async {
  final bikes = bikeController.bikes.toList();
  // Not a bike id: those are UUIDs.
  const addBike = 'add-bike';
  final selected = await showAppAnchoredPopup<String>(
    context: context,
    anchorKey: anchorKey,
    title: 'Switch motorcycle',
    popupKey: const ValueKey('bike-picker-popup'),
    builder: (dialogContext) => ListView.separated(
      shrinkWrap: true,
      padding: AppInsets.menu,
      itemCount: bikes.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) => index == bikes.length
          ? ListTile(
              leading: const Icon(Icons.add_rounded),
              title: const TrText('Add Bike'),
              onTap: () => Navigator.of(dialogContext).pop(addBike),
            )
          : _BikePickerRow(
              bike: bikes[index],
              selected: bikes[index].id == activeBikeId,
              onTap: () => Navigator.of(dialogContext).pop(bikes[index].id),
            ),
    ),
  );
  if (selected != addBike) return selected;
  if (context.mounted) await openPage<void>(context, const BikeFormView());
  return null;
}

class _BikePickerRow extends StatelessWidget {
  const _BikePickerRow({
    required this.bike,
    required this.selected,
    required this.onTap,
  });

  final Bike bike;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final foreground = selected
        ? palette.accentForeground
        : palette.primaryText;
    final details = [
      bike.manufacturer.trim(),
      bike.model.trim(),
    ].where((value) => value.isNotEmpty).join(' · ');

    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? palette.accentSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.md),
          onTap: onTap,
          child: Padding(
            padding: AppInsets.menuItem,
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: selected
                        ? foreground.withValues(alpha: 0.12)
                        : palette.surface,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Icon(
                    Icons.two_wheeler_rounded,
                    size: AppIconSize.md,
                    color: selected ? foreground : palette.primaryAccent,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bike.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (details.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          details,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(
                            color: selected
                                ? foreground
                                : palette.secondaryText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: AppIconSize.md,
                  child: selected
                      ? Icon(
                          Icons.check_circle_rounded,
                          size: AppIconSize.md,
                          color: foreground,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> confirmBikeDeletion(
  BuildContext context, {
  required String bikeName,
}) => confirmAppAction(
  context,
  title: 'Delete Bike',
  message: 'Delete @bike and everything recorded for it?'.txParams({
    'bike': bikeName,
  }),
  confirmLabel: 'Delete',
);
