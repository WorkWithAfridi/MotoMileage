import 'package:flutter/material.dart';

import '../../localization/localized_text.dart';
import '../theme/app_palette.dart';
import '../tokens/app_metrics.dart';
import '../../utils/formatters.dart';
import 'app_feedback.dart';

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
    this.onDelete,
    this.canSave,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final String saveLabel;
  final Future<void> Function() onSave;

  /// Shown in the app bar when editing an existing record. Asks first.
  final Future<void> Function()? onDelete;

  /// A last question once the fields are valid, e.g. an unlikely odometer.
  /// Returning false keeps the form open.
  final Future<bool> Function()? canSave;

  /// Whether a form is on screen or under another page, so nothing else
  /// should open over unsaved input.
  static bool get isOpen => _AppFormPageState._open > 0;

  @override
  State<AppFormPage> createState() => _AppFormPageState();
}

class _AppFormPageState extends State<AppFormPage> {
  static int _open = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _open++;
  }

  @override
  void dispose() {
    _open--;
    super.dispose();
  }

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
      if (widget.canSave != null && !await widget.canSave!()) return;
      if (!mounted) return;
      await widget.onSave();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmAppAction(
      context,
      title: 'Delete this?',
      message: 'This record will be removed from this phone.',
      confirmLabel: 'Delete',
    );
    if (confirmed) await widget.onDelete!();
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return Scaffold(
      appBar: AppBar(
        title: TrText(widget.title),
        actions: [
          if (widget.onDelete != null)
            IconButton(
              tooltip: 'Delete'.tx,
              onPressed: _saving ? null : _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: widget.formKey,
          child: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.sectionGap,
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
                          // At large text sizes the save label needs the
                          // whole row; the back button still cancels.
                          if (MediaQuery.textScalerOf(context).scale(10) <
                              16) ...[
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
                          ],
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _saving ? null : _save,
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
                                          color: palette.onPrimaryAccent,
                                        )
                                      : Icon(
                                          Icons.check_rounded,
                                          key: const ValueKey('ready'),
                                          size: AppIconSize.sm,
                                        ),
                                ),
                              ),
                              label: TrText(
                                widget.saveLabel,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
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

/// A titled group of fields, straight on the canvas.
class AppFormSection extends StatelessWidget {
  const AppFormSection({
    super.key,
    this.title,
    this.description,
    required this.children,
  });

  final String? title;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.fieldGap,
      children: [
        if (title != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: TrText(title!, style: text.titleLarge),
              ),
              if (description != null)
                TrText(
                  description!,
                  style: text.bodyMedium?.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
            ],
          ),
        ...children,
      ],
    );
  }
}

/// A number field that accepts "4.2", "4,2" and "1,234".
class AppNumberField extends StatelessWidget {
  const AppNumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.helper,
    this.required = true,
    this.allowZero = false,
    this.onChanged,
    this.style,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;

  /// Already localized.
  final String? helper;
  final bool required;
  final bool allowZero;
  final ValueChanged<String>? onChanged;
  final TextStyle? style;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    textInputAction: TextInputAction.next,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    style: style,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label.tx,
      suffixText: suffix == null ? null : ' $suffix',
      helperText: helper,
      helperMaxLines: 3,
    ),
    validator: (raw) {
      if ((raw ?? '').trim().isEmpty) return required ? 'Required'.tx : null;
      final value = AppFormatters.parse(raw);
      return value == null || (value == 0 && !allowZero) ? 'Invalid'.tx : null;
    },
  );
}

class AppFormDateField extends StatelessWidget {
  const AppFormDateField({
    super.key,
    required this.date,
    required this.onChanged,
    this.label = 'Date',
    this.allowFuture = false,
  });

  final DateTime? date;
  final ValueChanged<DateTime> onChanged;
  final String label;

  /// Papers expire in the future; records happened in the past.
  final bool allowFuture;

  Future<void> _pick(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final last = allowFuture
        ? DateTime(now.year + 50)
        : DateTime(now.year, now.month, now.day);
    final current = date ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(last) ? last : current,
      firstDate: DateTime(1980),
      lastDate: last,
    );
    if (picked == null || !context.mounted) return;
    final today =
        picked.year == now.year &&
        picked.month == now.month &&
        picked.day == now.day;
    // Keep the time for today so records stay in the order they were made.
    onChanged(
      today && !allowFuture
          ? now
          : DateTime(picked.year, picked.month, picked.day, 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.control),
        onTap: () => _pick(context),
        child: InputDecorator(
          isEmpty: date == null,
          decoration: InputDecoration(
            labelText: label.tx,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: date == null
              ? null
              : Text(
                  AppFormatters.date(date!),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
        ),
      ),
    );
  }
}

/// Related controls share a row only when both labels and values have room.
class AppFormFieldRow extends StatelessWidget {
  const AppFormFieldRow({super.key, required this.children, this.flex});
  final List<Widget> children;

  /// Width shares, one per child. Equal when left out.
  final List<int>? flex;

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
        children: [
          for (final (index, child) in children.indexed)
            Expanded(flex: flex?[index] ?? 1, child: child),
        ],
      );
    },
  );
}
