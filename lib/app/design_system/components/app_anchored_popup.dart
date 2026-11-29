import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';

/// A flat anchored picker, separated from the page by tint, outline and scrim.
Future<T?> showAppAnchoredPopup<T>({
  required BuildContext context,
  required GlobalKey anchorKey,
  required String title,
  required WidgetBuilder builder,
  double preferredWidth = 360,
  double maxHeight = 480,
  Key popupKey = const ValueKey('app-anchored-popup'),
}) {
  final overlay =
      Navigator.of(
            context,
            rootNavigator: true,
          ).overlay!.context.findRenderObject()!
          as RenderBox;
  Rect? anchorRect() {
    final anchor = anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (anchor == null || !anchor.attached) return null;
    return Rect.fromPoints(
      anchor.localToGlobal(Offset.zero, ancestor: overlay),
      anchor.localToGlobal(
        anchor.size.bottomRight(Offset.zero),
        ancestor: overlay,
      ),
    );
  }

  final initialRect = anchorRect();
  if (initialRect == null) return Future<T?>.value();
  final palette = appPaletteOf(context);

  return showDialog<T>(
    context: context,
    useSafeArea: false,
    barrierColor: Colors.black.withValues(alpha: 0.22),
    builder: (dialogContext) => LayoutBuilder(
      builder: (context, constraints) {
        final rect = anchorRect() ?? initialRect;
        final safePadding = MediaQuery.paddingOf(context);
        const margin = AppSpacing.lg;
        final leftMargin = margin + safePadding.left;
        final rightMargin = margin + safePadding.right;
        final width = math.min(
          preferredWidth,
          math.max(0.0, constraints.maxWidth - leftMargin - rightMargin),
        );
        final left = rect.left
            .clamp(
              leftMargin,
              math.max(leftMargin, constraints.maxWidth - width - rightMargin),
            )
            .toDouble();
        final below = math.max(
          0.0,
          constraints.maxHeight -
              safePadding.bottom -
              margin -
              rect.bottom -
              AppSpacing.sm,
        );
        final above = math.max(
          0.0,
          rect.top - safePadding.top - margin - AppSpacing.sm,
        );
        final showBelow = below >= math.min(320, above);

        return Stack(
          children: [
            Positioned(
              left: left,
              width: width,
              top: showBelow ? rect.bottom + AppSpacing.sm : null,
              bottom: showBelow
                  ? null
                  : constraints.maxHeight - rect.top + AppSpacing.sm,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.min(maxHeight, showBelow ? below : above),
                ),
                child: Semantics(
                  scopesRoute: true,
                  explicitChildNodes: true,
                  namesRoute: true,
                  label: title.tx,
                  child: Material(
                    key: popupKey,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    color: Color.alphaBlend(
                      palette.primaryAccent.withValues(alpha: 0.06),
                      palette.elevatedSurface,
                    ),
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      side: BorderSide(
                        color: palette.primaryAccent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: AppInsets.menuHeader,
                          child: Row(
                            children: [
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: TrText(
                                    title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: palette.primaryText,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: MaterialLocalizations.of(
                                  context,
                                ).closeButtonTooltip,
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: AppIconSize.sm,
                                  color: palette.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: palette.outline),
                        Flexible(child: builder(dialogContext)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
