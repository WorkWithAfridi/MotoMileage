import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/bike_controller.dart';
import '../../design_system/components/app_paper.dart';
import '../../design_system/tokens/app_metrics.dart';
import '../../localization/localized_text.dart';
import 'bike_selector_menu.dart';

/// Signal dot and the active bike's name. Opens the bike picker.
class BikeSwitcher extends StatefulWidget {
  const BikeSwitcher({super.key});

  @override
  State<BikeSwitcher> createState() => _BikeSwitcherState();
}

class _BikeSwitcherState extends State<BikeSwitcher> {
  final _anchor = GlobalKey();

  Future<void> _open(BikeController controller) async {
    final selected = await showBikeSelectorMenu(
      context: context,
      anchorKey: _anchor,
      bikeController: controller,
      activeBikeId: controller.activeBikeId.value,
    );
    if (selected != null) await controller.setActiveBike(selected);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BikeController>();
    return Obx(() {
      final name = controller.activeBike?.name ?? '';
      return Semantics(
        button: true,
        label: '@bike. Switch motorcycle'.txParams({'bike': name}),
        excludeSemantics: true,
        child: InkWell(
          key: _anchor,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          onTap: () => _open(controller),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Row(
              children: [
                const SignalDot(),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const Icon(Icons.expand_more_rounded),
              ],
            ),
          ),
        ),
      );
    });
  }
}
