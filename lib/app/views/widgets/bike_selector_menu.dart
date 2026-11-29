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
  return showMenu<String>(
    context: context,
    position: position,
    elevation: 10,
    color: palette.elevatedSurface,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.black.withValues(alpha: 0.16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
    ),
    constraints: BoxConstraints(
      minWidth: anchor.size.width,
      maxWidth: anchor.size.width,
      maxHeight: 340,
    ),
    items: bikeController.bikes
        .map(
          (bike) => PopupMenuItem<String>(
            value: bike.id,
            child: Row(
              children: [
                Expanded(child: TrText('${bike.name} (${bike.model})')),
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
