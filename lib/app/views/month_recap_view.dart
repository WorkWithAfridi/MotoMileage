import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_feedback.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../design_system/tokens/app_typography.dart';
import '../localization/localized_text.dart';
import '../models/bike.dart';
import '../models/month_recap.dart';
import '../utils/formatters.dart';
import '../utils/share_utils.dart';
import '../utils/units.dart';

/// One month of one bike, as an image that can be shared.
class MonthRecapView extends StatefulWidget {
  const MonthRecapView({super.key, required this.month});

  final DateTime month;

  @override
  State<MonthRecapView> createState() => _MonthRecapViewState();
}

class _MonthRecapViewState extends State<MonthRecapView> {
  final _image = GlobalKey();
  final _dashboard = Get.find<DashboardController>();
  late DateTime _month = DateTime(widget.month.year, widget.month.month);

  /// Money stays out of a shared image unless the rider asks for it.
  bool _showCosts = false;

  Future<void> _share() async {
    try {
      final boundary =
          _image.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(
        pixelRatio: 1080 / boundary.size.width,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await shareBytes(data!.buffer.asUint8List(), 'moto_mileage_month.png');
    } catch (_) {
      if (mounted) showAppMessage(context, '', 'The image could not be made.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bike = Get.find<BikeController>().activeBike!;
    final recap = _dashboard.recap(_month);
    final now = _dashboard.now;
    void step(int months) =>
        setState(() => _month = DateTime(_month.year, _month.month + months));
    return Scaffold(
      appBar: AppBar(
        title: const TrText('Month in review'),
        actions: [
          IconButton(
            tooltip: 'Previous month'.tx,
            onPressed: () => step(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: 'Next month'.tx,
            onPressed: _month.isBefore(DateTime(now.year, now.month))
                ? () => step(1)
                : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: PaperScroll(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: RepaintBoundary(
                key: _image,
                // The image looks the same whatever the reader's text size.
                child: MediaQuery.withNoTextScaling(
                  child: MonthRecapCard(
                    recap: recap,
                    bike: bike,
                    now: now,
                    showCosts: _showCosts,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const TrText('Show costs in the image'),
            value: _showCosts,
            onChanged: (value) => setState(() => _showCosts = value),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: recap.isEmpty ? null : _share,
            icon: const Icon(Icons.ios_share_rounded),
            label: const TrText('Share image'),
          ),
          if (recap.isEmpty)
            const PaperEmpty(message: 'Nothing was logged in this month.'),
        ],
      ),
    );
  }
}

class MonthRecapCard extends StatelessWidget {
  const MonthRecapCard({
    super.key,
    required this.recap,
    required this.bike,
    required this.now,
    required this.showCosts,
  });

  final MonthRecap recap;
  final Bike bike;
  final DateTime now;
  final bool showCosts;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final units = Units.of(bike);
    final settings = Get.find<SettingsController>().settings.value;
    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        border: Border.all(color: palette.outline),
      ),
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SignalDot(),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  bike.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(AppFormatters.month(recap.month), style: text.titleLarge),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                text: units.number(recap.distance),
                children: [
                  TextSpan(
                    text: ' ${units.distanceUnit}',
                    style: text.titleLarge,
                  ),
                ],
              ),
              style: AppTypography.heroMetric(text.displayLarge),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PaperFigures(
            figures: [
              PaperFigure(
                value: recap.mileage == null
                    ? '—'
                    : units.number(recap.mileage!, 1),
                unit: recap.mileage == null ? null : units.mileageUnit,
                label: 'Average mileage',
              ),
              PaperFigure(
                value: AppFormatters.count(recap.refuels),
                label: 'Refuels',
              ),
              PaperFigure(
                value: AppFormatters.count(recap.services),
                label: 'Services',
              ),
            ],
          ),
          if (showCosts) ...[
            const SizedBox(height: AppSpacing.lg),
            const Divider(height: 1),
            PaperRow(
              title: 'Total cost'.tx,
              value: AppFormatters.roughMoney(
                settings,
                recap.fuelCost + recap.otherCost,
              ),
            ),
            const Divider(height: 1),
          ],
          const SizedBox(height: AppSpacing.xl),
          DotCalendar(month: recap.month, filled: recap.loggedDays, today: now),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Moto Mileage',
            style: text.labelMedium?.copyWith(color: palette.secondaryText),
          ),
        ],
      ),
    );
  }
}
