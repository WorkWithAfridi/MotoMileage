import 'package:flutter/material.dart';

import '../data/app_tips_database.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../localization/localized_text.dart';

class TipsView extends StatefulWidget {
  const TipsView({super.key});

  @override
  State<TipsView> createState() => _TipsViewState();
}

class _TipsViewState extends State<TipsView> {
  bool _showFuel = true;

  @override
  Widget build(BuildContext context) {
    final tips = _showFuel
        ? AppTipsDatabase.fuelTips
        : AppTipsDatabase.maintenanceTips;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const TrText('Tips Library')),
      body: PaperScroll(
        storageKey: 'tips-$_showFuel',
        children: [
          TrText(
            'Local knowledge base with practical riding and upkeep guidance.',
            style: text.bodyLarge?.copyWith(
              color: appPaletteOf(context).secondaryText,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PaperChips<bool>(
            options: const [(true, 'Fuel'), (false, 'Service')],
            selected: _showFuel,
            onSelected: (value) => setState(() => _showFuel = value),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final tip in tips) ...[
            const Divider(height: 1),
            PaperRow(title: tip.title.tx, subtitle: tip.description.tx),
          ],
        ],
      ),
    );
  }
}
