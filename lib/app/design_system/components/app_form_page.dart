import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';
import 'app_surface.dart';

/// Shared full-screen editing flow. Actions stay above the keyboard and are
/// outside the content cards, so every module has one obvious save action.
class AppFormPage extends StatefulWidget {
  const AppFormPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.saveLabel,
    required this.onSave,
    required this.actionColor,
    required this.onActionColor,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final String saveLabel;
  final Future<void> Function() onSave;
  final Color actionColor;
  final Color onActionColor;

  @override
  State<AppFormPage> createState() => _AppFormPageState();
}

class _AppFormPageState extends State<AppFormPage> {
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final invalid = widget.formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !invalid.first.mounted) return;
      await Scrollable.ensureVisible(
        invalid.first.context,
        alignment: 0.15,
        duration: AppMotion.durationFor(context, AppMotion.standard),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return Scaffold(
      appBar: AppBar(title: TrText(widget.title)),
      body: SafeArea(
        top: false,
        child: Form(
          key: widget.formKey,
          child: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: AppInsets.page,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.cardGap,
                          children: widget.children,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.background,
                  border: Border(top: BorderSide(color: palette.outline)),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenPadding,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: _saving
                                ? null
                                : () => Navigator.of(context).maybePop(),
                            child: Text(
                              MaterialLocalizations.of(
                                context,
                              ).cancelButtonLabel,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.iconGap),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _saving ? null : _save,
                              style: FilledButton.styleFrom(
                                backgroundColor: widget.actionColor,
                                foregroundColor: widget.onActionColor,
                              ),
                              icon: SizedBox.square(
                                dimension: AppIconSize.sm,
                                child: AnimatedSwitcher(
                                  duration: AppMotion.durationFor(
                                    context,
                                    AppMotion.press,
                                  ),
                                  transitionBuilder: (child, animation) =>
                                      FadeTransition(
                                        opacity: animation,
                                        child: ScaleTransition(
                                          scale: animation,
                                          child: child,
                                        ),
                                      ),
                                  child: _saving
                                      ? CircularProgressIndicator(
                                          key: const ValueKey('saving'),
                                          strokeWidth: 2,
                                          color: widget.onActionColor,
                                        )
                                      : Icon(
                                          Icons.check_rounded,
                                          key: const ValueKey('ready'),
                                          size: AppIconSize.sm,
                                        ),
                                ),
                              ),
                              label: TrText(widget.saveLabel),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A feature-colored introduction using the homepage's large faded artwork.
class AppFormIntro extends StatelessWidget {
  const AppFormIntro({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.surface,
    required this.foreground,
    this.child,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color surface;
  final Color foreground;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppSurface(
      color: surface,
      iconColor: foreground,
      backgroundIcon: icon,
      radius: AppRadii.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: AppIconSize.lg),
          const SizedBox(height: AppSpacing.contentGap),
          Text(
            title,
            style: text.headlineSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.labelGap),
          TrText(
            description,
            style: text.bodyMedium?.copyWith(color: foreground),
          ),
          if (child != null) ...[
            const SizedBox(height: AppSpacing.contentGap),
            child!,
          ],
        ],
      ),
    );
  }
}

/// Field groups use a light heading rather than the larger Settings badges.
class AppFormSection extends StatelessWidget {
  const AppFormSection({
    super.key,
    required this.title,
    required this.icon,
    required this.foreground,
    required this.children,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final Color foreground;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return AppSurface(
      backgroundIcon: icon,
      iconColor: foreground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: AppIconSize.md, color: foreground),
              const SizedBox(width: AppSpacing.iconGap),
              Expanded(
                child: TrText(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: palette.primaryText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (children.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.contentGap),
            ...children,
          ],
        ],
      ),
    );
  }
}

class AppFormDateField extends StatelessWidget {
  const AppFormDateField({
    super.key,
    required this.date,
    required this.onChanged,
    required this.foreground,
  });

  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Pick Date'.tx,
      child: Material(
        color: foreground.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.md),
          onTap: () async {
            FocusManager.instance.primaryFocus?.unfocus();
            final picked = await showDatePicker(
              context: context,
              initialDate: date,
              firstDate: DateTime(2000),
              lastDate: DateTime.now().add(const Duration(days: 1)),
            );
            if (picked != null && context.mounted) onChanged(picked);
          },
          child: Padding(
            padding: AppInsets.control,
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: AppIconSize.sm,
                  color: foreground,
                ),
                const SizedBox(width: AppSpacing.iconGap),
                Expanded(
                  child: Text(
                    MaterialLocalizations.of(context).formatMediumDate(date),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.iconGap),
                Icon(
                  Icons.edit_calendar_rounded,
                  size: AppIconSize.sm,
                  color: foreground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Related controls share a row only when both labels and values have room.
class AppFormFieldRow extends StatelessWidget {
  const AppFormFieldRow({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 280 ||
          MediaQuery.textScalerOf(context).scale(1) > 1.2) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.fieldGap,
          children: children,
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.fieldGap,
        children: [for (final child in children) Expanded(child: child)],
      );
    },
  );
}
