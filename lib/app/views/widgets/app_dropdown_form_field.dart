import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/components/app_anchored_popup.dart';
import '../../design_system/theme/app_palette.dart';
import '../../design_system/tokens/app_metrics.dart';

class AppDropdownFormField<T> extends StatefulWidget {
  const AppDropdownFormField({
    super.key,
    required this.items,
    required this.onChanged,
    this.initialValue,
    this.decoration,
    this.validator,
    this.selectedItemBuilder,
    this.autovalidateMode,
    this.menuMaxHeight,
    this.itemHeight = 52,
    this.isExpanded = true,
    this.isDense = true,
  });

  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final T? initialValue;
  final InputDecoration? decoration;
  final FormFieldValidator<T>? validator;
  final DropdownButtonBuilder? selectedItemBuilder;
  final AutovalidateMode? autovalidateMode;
  final double? menuMaxHeight;
  final double itemHeight;
  final bool isExpanded;
  final bool isDense;

  @override
  State<AppDropdownFormField<T>> createState() =>
      _AppDropdownFormFieldState<T>();
}

class _AppDropdownFormFieldState<T> extends State<AppDropdownFormField<T>> {
  final GlobalKey _fieldKey = GlobalKey();
  final FocusNode _focusNode = FocusNode(debugLabel: 'Dropdown field');
  bool _isOpen = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  bool get _enabled =>
      widget.onChanged != null &&
      widget.items.isNotEmpty &&
      (widget.decoration?.enabled ?? true);

  Future<void> _showPopupMenu(FormFieldState<T> field) async {
    if (_isOpen || !_enabled) return;
    final box = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    _focusNode.requestFocus();
    final items = List<DropdownMenuItem<T>>.of(widget.items);
    final selectedIndex = items.indexWhere((item) => item.value == field.value);
    setState(() => _isOpen = true);
    int? result;
    try {
      result = await showAppAnchoredPopup<int>(
        context: context,
        anchorKey: _fieldKey,
        title: widget.decoration?.labelText ?? 'Select an option',
        preferredWidth: math.max(240, box.size.width),
        maxHeight: widget.menuMaxHeight ?? 400,
        popupKey: const ValueKey('dropdown-popup'),
        builder: (context) => _DropdownOptions<T>(
          items: items,
          selectedIndex: selectedIndex,
          itemHeight: widget.itemHeight,
        ),
      );
    } finally {
      if (mounted) setState(() => _isOpen = false);
    }
    if (!mounted || !field.mounted || result == null || !_enabled) return;
    final value = items[result].value;
    if (!widget.items.any((item) => item.value == value && item.enabled)) {
      return;
    }
    field.didChange(value);
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: _enabled ? palette.primaryText : palette.secondaryText,
    );

    return _DropdownField<T>(
      initialValue: widget.initialValue,
      enabled: _enabled,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (field) {
        final selectedIndex = widget.items.indexWhere(
          (item) => item.value == field.value,
        );
        final selectedChildren = widget.selectedItemBuilder?.call(context);
        assert(
          selectedChildren == null ||
              selectedChildren.length == widget.items.length,
        );
        final displayChild = selectedIndex < 0
            ? const SizedBox.shrink()
            : selectedChildren?[selectedIndex] ??
                  widget.items[selectedIndex].child;
        final decoration = (widget.decoration ?? const InputDecoration())
            .applyDefaults(InputDecorationTheme.of(context))
            .copyWith(
              enabled: _enabled,
              isDense: widget.isDense,
              fillColor: _isOpen ? palette.accentSurface : null,
              suffixIcon: Padding(
                padding: AppInsets.accessory,
                child: AnimatedRotation(
                  turns: _isOpen ? 0.5 : 0,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : AppMotion.press,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _enabled ? palette.accentSurface : palette.surface,
                      borderRadius: BorderRadius.circular(AppRadii.xs),
                    ),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: AppIconSize.md,
                      color: _enabled
                          ? palette.accentForeground
                          : palette.disabled,
                    ),
                  ),
                ),
              ),
              errorText: field.errorText,
            );

        return Semantics(
          button: true,
          enabled: _enabled,
          expanded: _isOpen,
          child: FocusableActionDetector(
            enabled: _enabled,
            focusNode: _focusNode,
            onFocusChange: (_) {
              if (mounted) setState(() {});
            },
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
              SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
              SingleActivator(LogicalKeyboardKey.arrowDown): ActivateIntent(),
            },
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  _showPopupMenu(field);
                  return null;
                },
              ),
            },
            child: InkWell(
              key: _fieldKey,
              canRequestFocus: false,
              borderRadius: BorderRadius.circular(AppRadii.md),
              onTap: _enabled ? () => _showPopupMenu(field) : null,
              child: InputDecorator(
                isEmpty: selectedIndex < 0,
                isFocused: _isOpen || _focusNode.hasFocus,
                decoration: decoration,
                child: DefaultTextStyle(
                  style: textStyle ?? const TextStyle(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: widget.isExpanded
                      ? Align(
                          heightFactor: 1,
                          alignment: AlignmentDirectional.centerStart,
                          child: displayChild,
                        )
                      : displayChild,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Keep controlled values in sync without marking external updates as user edits.
class _DropdownField<T> extends FormField<T> {
  const _DropdownField({
    required super.builder,
    super.initialValue,
    super.enabled,
    super.validator,
    super.autovalidateMode,
  });

  @override
  FormFieldState<T> createState() => _DropdownFieldState<T>();
}

class _DropdownFieldState<T> extends FormFieldState<T> {
  @override
  void didUpdateWidget(covariant FormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      setValue(widget.initialValue);
    }
  }
}

class _DropdownOptions<T> extends StatefulWidget {
  const _DropdownOptions({
    required this.items,
    required this.selectedIndex,
    required this.itemHeight,
  });
  final List<DropdownMenuItem<T>> items;
  final int selectedIndex;
  final double itemHeight;

  @override
  State<_DropdownOptions<T>> createState() => _DropdownOptionsState<T>();
}

class _DropdownOptionsState<T> extends State<_DropdownOptions<T>> {
  final GlobalKey _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selectedContext = _selectedKey.currentContext;
      if (mounted && selectedContext != null) {
        Scrollable.ensureVisible(selectedContext, alignment: 0.5);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return SingleChildScrollView(
      padding: AppInsets.menu,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < widget.items.length; index++)
            Padding(
              key: index == widget.selectedIndex ? _selectedKey : null,
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Semantics(
                selected: index == widget.selectedIndex,
                enabled: widget.items[index].enabled,
                child: Material(
                  color: index == widget.selectedIndex
                      ? palette.accentSurface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    autofocus:
                        widget.items[index].enabled &&
                        (index == widget.selectedIndex ||
                            (widget.selectedIndex < 0 &&
                                index ==
                                    widget.items.indexWhere(
                                      (item) => item.enabled,
                                    ))),
                    onTap: widget.items[index].enabled
                        ? () => Navigator.of(context).pop(index)
                        : null,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: math.max(
                          widget.itemHeight,
                          AppSpacing.minTouchTarget,
                        ),
                      ),
                      child: Padding(
                        padding: AppInsets.menuItem,
                        child: Row(
                          children: [
                            Expanded(
                              child: DefaultTextStyle(
                                style: Theme.of(context).textTheme.bodyMedium!
                                    .copyWith(
                                      color: !widget.items[index].enabled
                                          ? palette.disabled
                                          : index == widget.selectedIndex
                                          ? palette.accentForeground
                                          : palette.primaryText,
                                      fontWeight: index == widget.selectedIndex
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                child: widget.items[index].child,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            SizedBox(
                              width: AppIconSize.md,
                              child: index == widget.selectedIndex
                                  ? Icon(
                                      Icons.check_circle_rounded,
                                      size: AppIconSize.md,
                                      color: widget.items[index].enabled
                                          ? palette.accentForeground
                                          : palette.disabled,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
