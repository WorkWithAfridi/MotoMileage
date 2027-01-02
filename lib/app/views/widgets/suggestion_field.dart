import 'package:flutter/material.dart';

import '../../design_system/theme/app_palette.dart';
import '../../design_system/tokens/app_metrics.dart';
import '../../localization/localized_text.dart';

/// Free text with suggestions from earlier records, most used first.
class SuggestionField extends StatefulWidget {
  const SuggestionField({
    super.key,
    required this.controller,
    required this.label,
    required this.suggestions,
  });

  final TextEditingController controller;
  final String label;

  /// One item per record; repeats count as use.
  final List<String> suggestions;

  @override
  State<SuggestionField> createState() => _SuggestionFieldState();
}

class _SuggestionFieldState extends State<SuggestionField> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  List<String> _matches(String raw) {
    final counts = <String, int>{};
    for (final item in widget.suggestions) {
      final name = item.trim();
      if (name.isNotEmpty) counts[name] = (counts[name] ?? 0) + 1;
    }
    final query = raw.trim().toLowerCase();
    final names = counts.keys.where((name) {
      final lower = name.toLowerCase();
      return lower != query && lower.contains(query);
    }).toList();
    names.sort((a, b) {
      final starts =
          (b.toLowerCase().startsWith(query) ? 1 : 0) -
          (a.toLowerCase().startsWith(query) ? 1 : 0);
      if (starts != 0) return starts;
      final used = counts[b]!.compareTo(counts[a]!);
      return used != 0 ? used : a.compareTo(b);
    });
    return names.take(6).toList();
  }

  @override
  Widget build(BuildContext context) {
    final palette = appPaletteOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => RawAutocomplete<String>(
        textEditingController: widget.controller,
        focusNode: _focusNode,
        optionsBuilder: (value) => _matches(value.text),
        fieldViewBuilder: (context, controller, focusNode, _) => TextFormField(
          controller: controller,
          focusNode: focusNode,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: widget.label.tx),
        ),
        optionsViewBuilder: (context, onSelected, options) => Align(
          alignment: AlignmentDirectional.topStart,
          child: Material(
            color: palette.elevatedSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.card),
              side: BorderSide(color: palette.borderStrong),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: 220,
                maxWidth: constraints.maxWidth,
              ),
              child: ListView(
                shrinkWrap: true,
                padding: AppInsets.menu,
                children: [
                  for (final option in options)
                    ListTile(
                      title: Text(option),
                      onTap: () => onSelected(option),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
