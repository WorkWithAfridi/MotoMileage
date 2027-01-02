import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../tokens/app_metrics.dart';

/// Full-screen secondary content with back navigation and keyboard-safe scroll.
class AppDetailPage extends StatelessWidget {
  const AppDetailPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TrText(title)),
      body: SafeArea(
        top: false,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          // Only hides the keyboard; nothing for a screen reader to do.
          excludeFromSemantics: true,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: AppInsets.page,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
