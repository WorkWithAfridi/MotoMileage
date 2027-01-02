import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../calculations/milestones.dart';
import '../../controllers/bike_controller.dart';
import '../../controllers/dashboard_controller.dart';
import '../../design_system/theme/app_palette.dart';
import '../../design_system/tokens/app_metrics.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../localization/localized_text.dart';
import '../../utils/units.dart';

String milestoneText(Milestone milestone, Units units) =>
    switch (milestone.kind) {
      MilestoneKind.odometer => '@distance on the clock'.txParams({
        'distance': units.distance(milestone.value.toDouble()),
      }),
      MilestoneKind.refuels => '@count refuels logged'.txParams({
        'count': milestone.value,
      }),
      MilestoneKind.years when milestone.value == 1 => 'One year of records'.tx,
      MilestoneKind.years => '@count years of records'.txParams({
        'count': milestone.value,
      }),
    };

/// Runs [save], closes the form, then marks a milestone if that save crossed
/// one. Takes the navigator because the form's own context is gone by then.
Future<void> saveWithMilestones(
  NavigatorState navigator,
  Future<void> Function() save,
) async {
  final dashboard = Get.find<DashboardController>();
  final before = {for (final item in dashboard.milestones) item.id};
  await save();
  if (!navigator.mounted) return;
  navigator.pop();
  final now = dashboard.now;
  final crossed = dashboard.milestones.where(
    (item) =>
        !before.contains(item.id) &&
        item.kind != MilestoneKind.years &&
        // Filling in old history is not a moment to celebrate.
        now.difference(item.reachedOn!).inDays < 7,
  );
  if (crossed.isEmpty) return;
  final units = Units.of(Get.find<BikeController>().activeBike);
  HapticFeedback.lightImpact();
  await showDialog<void>(
    context: navigator.context,
    builder: (_) => MilestoneDialog(
      figure: units.number(crossed.first.value.toDouble()),
      message: milestoneText(crossed.first, units),
    ),
  );
}

class MilestoneDialog extends StatelessWidget {
  const MilestoneDialog({
    super.key,
    required this.figure,
    required this.message,
  });

  final String figure;
  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final duration = AppMotion.durationFor(
      context,
      const Duration(milliseconds: 700),
    );
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: duration,
                  curve: AppMotion.enterCurve,
                  builder: (context, value, child) => CustomPaint(
                    painter: _BurstPainter(
                      progress: value,
                      ink: palette.primaryText,
                      signal: palette.signal,
                    ),
                    child: child,
                  ),
                  child: SizedBox(
                    height: 180,
                    width: 260,
                    child: Center(
                      child: FittedBox(
                        child: Text(
                          figure,
                          style: AppTypography.metric(text.displayLarge),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const TrText('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter({
    required this.progress,
    required this.ink,
    required this.signal,
  });

  final double progress;
  final Color ink;
  final Color signal;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (var i = 0; i < 18; i++) {
      final angle = i * 2 * math.pi / 18;
      final reach = 0.62 + 0.38 * progress;
      final offset = Offset(
        math.cos(angle) * size.width / 2 * reach,
        math.sin(angle) * size.height / 2 * reach,
      );
      canvas.drawCircle(
        center + offset,
        (i.isEven ? 5 : 3) * progress,
        Paint()..color = i == 13 ? signal : ink,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.progress != progress;
}
