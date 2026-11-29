import 'package:flutter/material.dart';

import '../../controllers/bike_controller.dart';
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
  final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
  final anchor = anchorKey.currentContext?.findRenderObject() as RenderBox?;
  if (anchor == null) return null;

  final topLeft = anchor.localToGlobal(Offset.zero, ancestor: overlay);
  final bottomRight = anchor.localToGlobal(
    anchor.size.bottomRight(Offset.zero),
    ancestor: overlay,
  );
  final position = RelativeRect.fromRect(
    Rect.fromPoints(topLeft, bottomRight).translate(0, AppSpacing.xs),
    Offset.zero & overlay.size,
  );

  final palette = appPaletteOf(context);
  final menuWidth = (overlay.size.width - 32).clamp(240.0, 320.0);
  return showMenu<String>(
    context: context,
    position: position,
    elevation: 0,
    color: palette.elevatedSurface,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
    ),
    menuPadding: const EdgeInsets.all(AppSpacing.xs),
    constraints: BoxConstraints(
      minWidth: menuWidth,
      maxWidth: menuWidth,
      maxHeight: 340,
    ),
    items: bikeController.bikes
        .map(
          (bike) => PopupMenuItem<String>(
            value: bike.id,
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${bike.name} (${bike.model})',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (bike.id == activeBikeId)
                  Icon(
                    Icons.check_rounded,
                    size: AppIconSize.sm,
                    color: palette.primaryAccent,
                  ),
              ],
            ),
          ),
        )
        .toList(),
  );
}

Future<bool> confirmBikeDeletion(
  BuildContext context, {
  required String bikeName,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(
            Icons.warning_amber_rounded,
            color: appPaletteOf(context).error,
          ),
          title: const TrText('Delete Bike'),
          content: Text(
            'Delete $bikeName and all of its fuel and maintenance records?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const TrText('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: appPaletteOf(context).error,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const TrText('Delete'),
            ),
          ],
        ),
      ) ??
      false;
}
