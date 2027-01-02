import 'package:flutter/material.dart';

import '../design_system/components/app_paper.dart';
import '../design_system/tokens/app_metrics.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Semantics(
          label: 'Moto Mileage',
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DotMeter(progress: 1, overdue: true, dot: 14),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Moto Mileage',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
