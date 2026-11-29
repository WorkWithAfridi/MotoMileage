import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../tokens/app_metrics.dart';

/// Uses the app's flat snackbar theme for feedback on every page.
void showAppMessage(BuildContext context, String title, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      padding: AppInsets.notice,
      margin: AppInsets.page,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrText(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.labelGap),
          TrText(message),
        ],
      ),
    ),
  );
}
