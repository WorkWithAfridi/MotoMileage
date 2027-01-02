import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../../utils/formatters.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';
import '../tokens/app_typography.dart';

/// Scrolling body of a tab or detail page: content sits straight on the
/// canvas, centred on wide screens.
class PaperScroll extends StatelessWidget {
  const PaperScroll({super.key, required this.children, this.storageKey});

  final List<Widget> children;
  final String? storageKey;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth > 760
            ? (constraints.maxWidth - 720) / 2
            : AppSpacing.screenPadding;
        return ListView(
          key: storageKey == null ? null : PageStorageKey(storageKey!),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            side,
            AppSpacing.md,
            side,
            AppSpacing.xxxxl,
          ),
          children: children,
        );
      },
    );
  }
}

/// Title row of a tab: a heavy title, then circular actions.
class PaperHeader extends StatelessWidget {
  const PaperHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
  });

  final String title;

  /// Already localized, e.g. the bike's name.
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = appPaletteOf(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: TrText(title, style: text.headlineLarge),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
            ],
          ),
        ),
        for (final action in actions) ...[
          const SizedBox(width: AppSpacing.xs),
          action,
        ],
      ],
    );
  }
}

/// The round ink "+" (or another primary glyph) in a header.
class PaperCircleButton extends StatelessWidget {
  const PaperCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return IconButton(
      tooltip: tooltip.tx,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: palette.primaryAccent,
        foregroundColor: palette.onPrimaryAccent,
      ),
      icon: Icon(icon),
    );
  }
}

/// A heading with its rows. Rows are separated by hairlines, not cards.
class PaperSection extends StatelessWidget {
  const PaperSection({
    super.key,
    required this.title,
    required this.children,
    this.action,
    this.ruled = true,
  });

  final String title;
  final List<Widget> children;
  final Widget? action;

  /// Draw a hairline above every child.
  final bool ruled;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            // Drops the action below the title when both do not fit.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: TrText(title, style: text.headlineSmall),
                ),
                ?action,
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final child in children) ...[
            if (ruled) const Divider(height: 1),
            child,
          ],
          if (ruled && children.isNotEmpty) const Divider(height: 1),
        ],
      ),
    );
  }
}

/// One flat row. Strings are shown as given: localize them first.
class PaperRow extends StatelessWidget {
  const PaperRow({
    super.key,
    required this.title,
    this.subtitle,
    this.urgent = false,
    this.value,
    this.leading,
    this.trailing,
    this.below,
    this.onTap,
  });

  final String title;
  final String? subtitle;

  /// Overdue or expired: the subtitle says so, in the signal colour.
  final bool urgent;
  final String? value;
  final Widget? leading;
  final Widget? trailing;
  final Widget? below;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = appPaletteOf(context);
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.4;
    final valueText = value == null
        ? null
        : Text(
            value!,
            textAlign: large ? TextAlign.start : TextAlign.end,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          );
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: text.titleMedium),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: text.bodyMedium?.copyWith(
                        color: urgent
                            ? palette.signalText
                            : palette.secondaryText,
                        fontWeight: urgent ? FontWeight.w600 : null,
                      ),
                    ),
                  // Large text needs the full width for both lines.
                  if (large) ?valueText,
                  if (below != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    below!,
                  ],
                ],
              ),
            ),
            if (valueText != null && !large) ...[
              const SizedBox(width: AppSpacing.md),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                ),
                child: valueText,
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.sm),
              trailing!,
            ] else if (onTap != null && value == null) ...[
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.chevron_right_rounded, color: palette.secondaryText),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return MergeSemantics(child: content);
    return InkWell(
      onTap: onTap,
      child: Semantics(button: true, child: content),
    );
  }
}

/// A figure and the words that explain it.
@immutable
class PaperFigure {
  const PaperFigure({
    required this.value,
    required this.label,
    this.unit,
    this.signal = false,
  });

  final String value;
  final String label;
  final String? unit;

  /// Needs attention: a signal dot and a label in the same colour.
  final bool signal;
}

/// Two or three figures side by side, split by hairlines. They stack when
/// there is not enough room for the text size in use.
class PaperFigures extends StatelessWidget {
  const PaperFigures({super.key, required this.figures});

  final List<PaperFigure> figures;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = appPaletteOf(context);
    Widget cell(PaperFigure figure) => MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                text: figure.value,
                children: [
                  if (figure.unit != null)
                    TextSpan(
                      text: ' ${figure.unit}',
                      style: text.labelMedium?.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                ],
              ),
              maxLines: 1,
              style: AppTypography.metric(text.headlineMedium),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (figure.signal) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: SignalDot(size: 8),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Expanded(
                child: TrText(
                  figure.label,
                  style: text.bodySmall?.copyWith(
                    color: figure.signal
                        ? palette.signalText
                        : palette.secondaryText,
                    fontWeight: figure.signal ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth / figures.length < 84 * scale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final figure in figures)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: cell(figure),
                ),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < figures.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: VerticalDivider(width: 1),
                  ),
                Expanded(child: cell(figures[i])),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// "Now" or "needs attention". Decorative: the words beside it say which.
class SignalDot extends StatelessWidget {
  const SignalDot({super.key, this.size = 12});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: appPaletteOf(context).signal,
      shape: BoxShape.circle,
    ),
  );
}

/// The one large reading on a screen. It rolls to a new value when a record
/// changes it, and never overflows.
class PaperHeroFigure extends StatelessWidget {
  const PaperHeroFigure({super.key, required this.value, required this.format});

  final double? value;
  final String Function(double) format;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.heroMetric(
      Theme.of(context).textTheme.displayLarge,
    );
    Widget figure(String data) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(data, maxLines: 1, style: style),
    );
    final target = value;
    if (target == null) return figure('—');
    return Semantics(
      label: format(target),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: target),
          duration: AppMotion.durationFor(
            context,
            const Duration(milliseconds: 700),
          ),
          curve: AppMotion.enterCurve,
          builder: (context, current, _) =>
              figure(format(current.roundToDouble())),
        ),
      ),
    );
  }
}

/// How much of a service interval is used: ten dots, plus a ringed eleventh
/// once it is overdue. Always shown next to a sentence that says the same, so
/// it is hidden from screen readers.
class DotMeter extends StatelessWidget {
  const DotMeter({
    super.key,
    required this.progress,
    this.overdue = false,
    this.dot = 10,
  });

  final double progress;
  final bool overdue;
  final double dot;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final gap = dot * 0.6;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: progress.clamp(0, 1).toDouble()),
        duration: AppMotion.durationFor(
          context,
          const Duration(milliseconds: 600),
        ),
        builder: (context, value, _) => CustomPaint(
          size: Size(dot * 11 + gap * 10, dot),
          painter: _DotMeterPainter(
            filled: overdue && value >= 1 ? 10 : (value * 10).floor(),
            overdue: overdue,
            dot: dot,
            gap: gap,
            ink: palette.primaryText,
            rule: palette.outline,
            signal: palette.signal,
          ),
        ),
      ),
    );
  }
}

class _DotMeterPainter extends CustomPainter {
  const _DotMeterPainter({
    required this.filled,
    required this.overdue,
    required this.dot,
    required this.gap,
    required this.ink,
    required this.rule,
    required this.signal,
  });

  final int filled;
  final bool overdue;
  final double dot;
  final double gap;
  final Color ink;
  final Color rule;
  final Color signal;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = dot / 2;
    final paint = Paint();
    for (var i = 0; i < 10; i++) {
      paint.color = i < filled ? ink : rule;
      canvas.drawCircle(
        Offset(radius + i * (dot + gap), radius),
        radius,
        paint,
      );
    }
    if (overdue) {
      paint
        ..color = signal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4;
      canvas.drawCircle(
        Offset(radius + 10 * (dot + gap), radius),
        radius - 1.2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DotMeterPainter old) =>
      old.filled != filled ||
      old.overdue != overdue ||
      old.ink != ink ||
      old.rule != rule ||
      old.signal != signal;
}

/// Single-choice chips that scroll sideways when they do not fit.
class PaperChips<T> extends StatelessWidget {
  const PaperChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  /// Value and translation key.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (value, label) in options)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: PaperChip(
                label: label,
                selected: value == selected,
                onSelected: () => onSelected(value),
              ),
            ),
        ],
      ),
    );
  }
}

class PaperChip extends StatelessWidget {
  const PaperChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return ChoiceChip(
      label: TrText(label),
      selected: selected,
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: selected ? palette.onPrimaryAccent : palette.primaryText,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}

/// A month of round days. Filled = something was logged, signal ring = today,
/// outline = still to come.
class DotCalendar extends StatelessWidget {
  const DotCalendar({
    super.key,
    required this.month,
    required this.filled,
    required this.today,
    this.palette,
  });

  final DateTime month;
  final Set<int> filled;
  final DateTime today;

  /// Overrides the theme, for images drawn in a fixed style.
  final AppPalette? palette;

  @override
  Widget build(BuildContext context) {
    final colors = palette ?? appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final material = MaterialLocalizations.of(context);
    final first = DateTime(month.year, month.month);
    final days = DateTime(month.year, month.month + 1, 0).day;
    // weekday is 1–7 from Monday; firstDayOfWeekIndex is 0–6 from Sunday.
    final offset = (first.weekday - material.firstDayOfWeekIndex) % 7;
    final todayIndex = DateTime(today.year, today.month, today.day);

    Widget day(int number) {
      final date = DateTime(month.year, month.month, number);
      final logged = filled.contains(number);
      final future = date.isAfter(todayIndex);
      final isToday = date == todayIndex;
      return Container(
        margin: const EdgeInsets.all(2.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: logged
              ? colors.primaryText
              : future
              ? null
              : colors.surfaceSubtle,
          border: isToday
              ? Border.all(color: colors.signal, width: 2.5)
              : future
              ? Border.all(color: colors.outline)
              : null,
        ),
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(
              AppFormatters.count(number),
              style: text.labelMedium?.copyWith(
                color: logged ? colors.background : colors.primaryText,
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: 'Days with a log: @days'.txParams({
        'days': filled.isEmpty
            ? '—'
            : (filled.toList()..sort()).map(AppFormatters.count).join(', '),
      }),
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Center(
                        child: Text(
                          material.narrowWeekdays[(material
                                      .firstDayOfWeekIndex +
                                  i) %
                              7],
                          textScaler: TextScaler.noScaling,
                          style: text.labelMedium?.copyWith(
                            color: colors.secondaryText,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              for (var week = 0; week * 7 < offset + days; week++)
                Row(
                  children: [
                    for (var column = 0; column < 7; column++)
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: switch (week * 7 + column - offset + 1) {
                            final number when number >= 1 && number <= days =>
                              day(number),
                            _ => const SizedBox.shrink(),
                          },
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A month of fuel cost per bar. The current month has the bold name.
class PaperMonthBars extends StatelessWidget {
  const PaperMonthBars({super.key, required this.bars});

  /// Short month name, amount, formatted amount.
  final List<({String label, double amount, String text})> bars;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    final peak = bars.fold(
      0.0,
      (max, bar) => bar.amount > max ? bar.amount : max,
    );
    return Semantics(
      label: bars.map((bar) => '${bar.label}: ${bar.text}').join('; '),
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < bars.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          bars[i].amount == 0 ? '' : bars[i].text,
                          style: text.labelSmall?.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AnimatedContainer(
                        duration: AppMotion.durationFor(
                          context,
                          AppMotion.large,
                        ),
                        curve: AppMotion.enterCurve,
                        height: peak == 0 ? 2 : 2 + 110 * bars[i].amount / peak,
                        decoration: BoxDecoration(
                          color: bars[i].amount == 0
                              ? palette.outline
                              : palette.costFuel,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          bars[i].label,
                          style: text.labelMedium?.copyWith(
                            fontWeight: i == bars.length - 1
                                ? FontWeight.w800
                                : FontWeight.w500,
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
    );
  }
}

/// Shares of one total as a single bar. The labelled rows below it are its
/// legend, so it is hidden from screen readers.
class PaperSplitBar extends StatelessWidget {
  const PaperSplitBar({super.key, required this.parts});

  final List<({Color color, double amount})> parts;

  @override
  Widget build(BuildContext context) {
    final total = parts.fold(0.0, (sum, part) => sum + part.amount);
    if (total <= 0) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 2,
            children: [
              for (final part in parts)
                if (part.amount > 0)
                  Expanded(
                    // Even a tiny share stays visible.
                    flex: (part.amount / total * 1000).round().clamp(10, 1000),
                    child: ColoredBox(color: part.color),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The colour key of a row in a chart's legend.
class PaperKeyDot extends StatelessWidget {
  const PaperKeyDot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// A thin proportional bar under a labelled amount.
class PaperShareBar extends StatelessWidget {
  const PaperShareBar({super.key, required this.share, this.signal = false});

  final double share;
  final bool signal;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: LinearProgressIndicator(
          value: share.clamp(0, 1).toDouble(),
          minHeight: 6,
          color: signal ? palette.signal : palette.primaryText,
          backgroundColor: palette.outline,
        ),
      ),
    );
  }
}

/// Plain guidance where a list would be.
class PaperEmpty extends StatelessWidget {
  const PaperEmpty({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: TrText(
      message,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: appPaletteOf(context).secondaryText,
      ),
    ),
  );
}
