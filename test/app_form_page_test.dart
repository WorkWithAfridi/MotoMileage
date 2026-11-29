import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/components/app_form_page.dart';
import 'package:motomileage/app/design_system/theme/app_palette.dart';
import 'package:motomileage/app/theme/app_theme.dart';

void main() {
  testWidgets(
    'save stays above the keyboard and prevents duplicate submissions',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final pending = Completer<void>();
      var submissions = 0;
      final theme = AppTheme.fromPreset(AppThemePreset.lavenderBloom);
      final palette = theme.extension<AppPalette>()!;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: AppFormPage(
            title: 'Add Bike',
            formKey: GlobalKey<FormState>(),
            saveLabel: 'Save Bike',
            actionColor: palette.primaryAccent,
            onActionColor: theme.colorScheme.onPrimary,
            onSave: () async {
              submissions++;
              await pending.future;
            },
            children: [
              for (var i = 0; i < 8; i++)
                TextFormField(initialValue: 'Field $i'),
            ],
          ),
        ),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      final button = find.byWidgetPredicate((widget) => widget is FilledButton);
      expect(tester.getRect(button).bottom, lessThanOrEqualTo(844 - 280));
      await tester.tap(button);
      await tester.pump();
      expect(submissions, 1);
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      await tester.tap(button);
      await tester.pump();
      expect(submissions, 1);
      pending.complete();
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );
}
