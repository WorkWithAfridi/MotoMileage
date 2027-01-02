import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';

/// Uses the app's flat snackbar theme for feedback on every page.
///
/// [title] may be empty when [message] says it all.
void showAppMessage(
  BuildContext context,
  String title,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      margin: AppInsets.page,
      // Flutter keeps a snackbar with an action on screen unless told not to.
      persist: false,
      duration: Duration(seconds: onAction == null ? 4 : 7),
      action: onAction == null
          ? null
          : SnackBarAction(label: actionLabel!.tx, onPressed: onAction),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) ...[
            TrText(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.labelGap),
          ],
          TrText(message),
        ],
      ),
    ),
  );
}

/// Asks before something that is hard to take back.
Future<bool> confirmAppAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          titlePadding: AppInsets.dialogTitle,
          contentPadding: AppInsets.dialogBody,
          actionsPadding: AppInsets.dialogActions,
          actionsOverflowButtonSpacing: AppSpacing.sm,
          title: TrText(title),
          content: SingleChildScrollView(child: TrText(message)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: TrText(cancelLabel ?? 'Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(
                  AppSpacing.minTouchTarget,
                  AppSpacing.controlHeight,
                ),
                backgroundColor: appPaletteOf(dialogContext).primaryAccent,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: TrText(confirmLabel),
            ),
          ],
        ),
      ) ??
      false;
}
