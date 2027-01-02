import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants.dart';
import '../../controllers/bike_controller.dart';
import '../../design_system/components/app_paper.dart';
import '../../design_system/theme/app_palette.dart';
import '../../design_system/tokens/app_metrics.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../localization/localized_text.dart';
import '../../utils/formatters.dart';
import '../../utils/units.dart';

/// The examples are always metric: there is no bike to take units from yet.
const _units = Units(
  distanceUnitKind: DistanceUnit.km,
  fuelUnitKind: FuelUnit.liters,
);

/// Eight tanks, the last two a little short. The point of keeping a record.
class TankStory extends StatelessWidget {
  const TankStory({super.key});

  static const _tanks = [42.0, 41.0, 42.0, 43.0, 41.0, 42.0, 37.0, 35.0];

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    bool short(int index) => index >= _tanks.length - 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: AppMotion.durationFor(
              context,
              const Duration(milliseconds: 700),
            ),
            curve: AppMotion.enterCurve,
            builder: (context, grown, _) => Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (index, tank) in _tanks.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _units.number(tank),
                              style: text.labelMedium?.copyWith(
                                color: short(index)
                                    ? palette.signalText
                                    : palette.secondaryText,
                                fontWeight: short(index)
                                    ? FontWeight.w700
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            height: 2 + 130 * tank / 43 * grown,
                            decoration: BoxDecoration(
                              color: short(index)
                                  ? palette.signal
                                  : palette.primaryText,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '@unit, tank by tank'.txParams({'unit': _units.mileageUnit}),
          style: text.bodyMedium?.copyWith(color: palette.secondaryText),
        ),
        const SizedBox(height: AppSpacing.lg),
        TrText(
          'Two short tanks in a row. Time to look at the chain.',
          style: text.titleMedium,
        ),
      ],
    );
  }
}

/// The app's one measurement, to try by hand.
class TryMileage extends StatefulWidget {
  const TryMileage({super.key});

  @override
  State<TryMileage> createState() => _TryMileageState();
}

class _TryMileageState extends State<TryMileage> {
  static const _distance = 310.0;
  double _fuel = 7.4;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final fuel = '${_units.number(_fuel, 1)} ${_units.fuelUnit}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                text: _units.number(_distance / _fuel, 1),
                children: [
                  TextSpan(
                    text: ' ${_units.mileageUnit}',
                    style: text.titleMedium?.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              style: AppTypography.heroMetric(text.displayLarge),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '@distance since the last full tank, @fuel to fill it again'.txParams(
            {'distance': _units.distance(_distance), 'fuel': fuel},
          ),
          style: text.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        _IdeaSlider(
          value: _fuel,
          min: 5,
          max: 11,
          divisions: 60,
          label: fuel,
          hint: 'Slide to change how much fuel it took.',
          onChanged: (value) => setState(() => _fuel = value),
        ),
      ],
    );
  }
}

/// Two jobs on the real dot meters, moved by an imaginary ride.
class TryService extends StatefulWidget {
  const TryService({super.key});

  @override
  State<TryService> createState() => _TryServiceState();
}

class _TryServiceState extends State<TryService> {
  static const _jobs = [
    (title: 'Chain Lube', every: 500.0),
    (title: 'Oil Change', every: 3000.0),
  ];
  double _ridden = 350;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ridden = _units.distance(_ridden);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final job in _jobs) ...[
          const Divider(height: 1),
          PaperRow(
            title: job.title.tx,
            subtitle: _ridden >= job.every
                ? '@distance overdue'.txParams({
                    'distance': _units.distance(_ridden - job.every),
                  })
                : '@distance left'.txParams({
                    'distance': _units.distance(job.every - _ridden),
                  }),
            urgent: _ridden >= job.every,
            below: DotMeter(
              progress: _ridden / job.every,
              overdue: _ridden >= job.every,
            ),
          ),
        ],
        const Divider(height: 1),
        const SizedBox(height: AppSpacing.lg),
        Text(
          '@distance since the last service'.txParams({'distance': ridden}),
          style: text.bodyLarge,
        ),
        _IdeaSlider(
          value: _ridden,
          min: 0,
          max: 3500,
          divisions: 70,
          label: ridden,
          hint: 'Slide to ride further.',
          onChanged: (value) => setState(() => _ridden = value),
        ),
      ],
    );
  }
}

class _IdeaSlider extends StatelessWidget {
  const _IdeaSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.label,
    required this.hint,
    required this.onChanged,
  });

  final double value;
  final double min;
  final double max;
  final int divisions;

  /// What a screen reader says for the value. Already localized.
  final String label;
  final String hint;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: palette.primaryText,
            inactiveTrackColor: palette.outline,
            thumbColor: palette.primaryText,
            activeTickMarkColor: Colors.transparent,
            inactiveTickMarkColor: Colors.transparent,
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 14,
              elevation: 0,
              pressedElevation: 0,
            ),
            // Lines the track up with the text above it.
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
            padding: const EdgeInsets.symmetric(vertical: 10),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            semanticFormatterCallback: (_) => label,
            onChanged: onChanged,
          ),
        ),
        TrText(
          hint,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: palette.secondaryText),
        ),
      ],
    );
  }
}

/// What happens from here, so the first empty weeks make sense.
class FirstSteps extends StatelessWidget {
  const FirstSteps({super.key});

  @override
  Widget build(BuildContext context) => IdeaList(
    numbered: true,
    items: [
      if (Get.find<BikeController>().bikes.isEmpty)
        (title: 'Today', detail: 'Add your bike and its odometer.'),
      (
        title: 'At your next refuel',
        detail: 'Fill to the top and log it. That is the starting line.',
      ),
      (
        title: 'One full tank later',
        detail: 'Your first real mileage appears.',
      ),
    ],
  );
}

/// Short statements as ruled rows, numbered when the order matters.
class IdeaList extends StatelessWidget {
  const IdeaList({super.key, required this.items, this.numbered = false});

  final List<({String title, String detail})> items;
  final bool numbered;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, item) in items.indexed) ...[
        const Divider(height: 1),
        PaperRow(
          leading: numbered
              ? Text(
                  AppFormatters.count(index + 1),
                  style: AppTypography.metric(
                    Theme.of(context).textTheme.headlineMedium,
                  ),
                )
              : null,
          title: item.title.tx,
          subtitle: item.detail.tx,
        ),
      ],
      const Divider(height: 1),
    ],
  );
}
