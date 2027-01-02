import 'package:flutter/foundation.dart';

@immutable
class AppTip {
  const AppTip({required this.title, required this.description});

  final String title;
  final String description;
}

class AppTipsDatabase {
  static const List<AppTip> fuelTips = [
    AppTip(
      title: 'Keep tire pressure correct',
      description:
          'Low tire pressure increases rolling resistance and fuel use. Check pressures weekly and before long rides.',
    ),
    AppTip(
      title: 'Accelerate smoothly',
      description:
          'Hard throttle bursts use significantly more fuel. Roll on the throttle progressively, especially in city traffic.',
    ),
    AppTip(
      title: 'Hold steady speed',
      description:
          'Frequent speed swings waste fuel. Use a smooth pace and avoid unnecessary braking and re-acceleration.',
    ),
    AppTip(
      title: 'Shift early at light load',
      description:
          'For normal riding, short-shifting keeps RPM lower and improves fuel efficiency.',
    ),
    AppTip(
      title: 'Avoid long warm-ups',
      description:
          'Modern engines need only brief warm-up. Extended idling burns fuel without covering distance.',
    ),
    AppTip(
      title: 'Use engine braking wisely',
      description:
          'Decelerating in gear can reduce fuel use compared to repeatedly blipping throttle while coasting.',
    ),
    AppTip(
      title: 'Plan routes with fewer stops',
      description:
          'Stop-and-go traffic is fuel intensive. Choose routes with smoother flow when possible.',
    ),
    AppTip(
      title: 'Reduce excess luggage',
      description:
          'Extra weight increases fuel demand. Remove tools or gear you do not need daily.',
    ),
    AppTip(
      title: 'Limit aerodynamic drag',
      description:
          'Large top boxes, open luggage, and poor posture can increase drag and fuel burn at speed.',
    ),
    AppTip(
      title: 'Use quality fuel from trusted stations',
      description:
          'Consistent fuel quality can improve combustion stability and reduce variability in mileage.',
    ),
    AppTip(
      title: 'Clean or replace air filter on schedule',
      description:
          'A restricted air filter can reduce efficiency and performance.',
    ),
    AppTip(
      title: 'Keep chain clean and lubricated',
      description:
          'Drivetrain friction directly affects fuel economy. A dry chain wastes energy.',
    ),
    AppTip(
      title: 'Maintain correct chain tension',
      description:
          'Over-tight or loose chains increase drag and losses. Adjust to the spec in your manual.',
    ),
    AppTip(
      title: 'Check wheel alignment',
      description:
          'Misalignment increases rolling resistance and tire scrub, harming economy.',
    ),
    AppTip(
      title: 'Use manufacturer oil grade',
      description:
          'Incorrect viscosity can increase internal engine drag and reduce mileage.',
    ),
    AppTip(
      title: 'Track fuel at full-tank method',
      description:
          'Fill to a consistent level each time for more accurate mileage trends.',
    ),
    AppTip(
      title: 'Reset trip meter at each fill',
      description:
          'Consistent trip tracking helps you spot fuel economy changes early.',
    ),
    AppTip(
      title: 'Monitor seasonal changes',
      description:
          'Cold weather, headwinds, and winter fuel blends often reduce mileage.',
    ),
    AppTip(
      title: 'Avoid unnecessary high RPM cruising',
      description:
          'Cruising at very high revs increases fuel consumption noticeably.',
    ),
    AppTip(
      title: 'Service spark plugs regularly',
      description:
          'Worn plugs can cause incomplete combustion and poor fuel efficiency.',
    ),
    AppTip(
      title: 'Use correct octane only if required',
      description:
          'Higher octane than recommended usually does not improve mileage in normal engines.',
    ),
    AppTip(
      title: 'Do not overfill tank',
      description:
          'Overfilling can cause evaporation and canister issues; stop at normal shutoff level.',
    ),
    AppTip(
      title: 'Refuel in cooler periods',
      description:
          'Morning or evening refueling may reduce vapor losses in very hot climates.',
    ),
    AppTip(
      title: 'Inspect for fuel leaks often',
      description: 'Small leaks are dangerous and waste fuel; fix immediately.',
    ),
    AppTip(
      title: 'Tune idle speed to spec',
      description:
          'Excessively high idle speed burns more fuel and can mask tune issues.',
    ),
    AppTip(
      title: 'Use smooth lane strategy',
      description:
          'Positioning for better traffic flow reduces abrupt throttle changes.',
    ),
    AppTip(
      title: 'Avoid carrying fuel with old ethanol mix',
      description: 'Stale fuel can hurt combustion quality and efficiency.',
    ),
    AppTip(
      title: 'Keep brakes from dragging',
      description:
          'Sticking calipers increase rolling resistance and fuel use.',
    ),
    AppTip(
      title: 'Ride in optimal gear for terrain',
      description:
          'Being one gear too low on flat roads usually costs unnecessary fuel.',
    ),
    AppTip(
      title: 'Watch for sudden mileage drops',
      description:
          'A sharp MPG decline can indicate maintenance issues like sensor, filter, or ignition faults.',
    ),
    AppTip(
      title: 'Use windshield appropriately',
      description:
          'A well-sized windshield can improve aerodynamics; poorly adjusted ones can increase turbulence.',
    ),
    AppTip(
      title: 'Minimize short cold starts',
      description:
          'Very short rides from cold engine state are less efficient than combined trips.',
    ),
    AppTip(
      title: 'Check wheel bearings',
      description:
          'Worn bearings create drag and heat, reducing efficiency and safety.',
    ),
    AppTip(
      title: 'Avoid constant clutch slipping',
      description:
          'Unnecessary slip wastes energy and increases component wear.',
    ),
    AppTip(
      title: 'Use throttle lock on highways cautiously',
      description:
          'Steadier throttle input can help economy on long, flat stretches.',
    ),
    AppTip(
      title: 'Refuel before reserve frequently',
      description: 'Consistent refill habits produce cleaner fuel trend data.',
    ),
    AppTip(
      title: 'Log fuel type consistently',
      description:
          'Mixing records from different fuels without notes can hide useful efficiency patterns.',
    ),
    AppTip(
      title: 'Check fuel cap seal',
      description: 'A damaged seal can allow vapor loss and contamination.',
    ),
    AppTip(
      title: 'Avoid aggressive launches',
      description: 'Most urban fuel waste comes from repeated hard starts.',
    ),
    AppTip(
      title: 'Review monthly fuel trends',
      description:
          'Use your logs to detect gradual economy decline before it becomes expensive.',
    ),
  ];

  static const List<AppTip> maintenanceTips = [
    AppTip(
      title: 'Follow service intervals',
      description:
          'Use your owner manual intervals as baseline and adjust for harsh riding conditions.',
    ),
    AppTip(
      title: 'Change engine oil on time',
      description:
          'Fresh oil protects internals, reduces wear, and supports smooth performance.',
    ),
    AppTip(
      title: 'Replace oil filter with oil changes',
      description:
          'A clean filter maintains proper oil flow and contaminant control.',
    ),
    AppTip(
      title: 'Inspect chain every 500-700 km',
      description:
          'Frequent checks prevent premature sprocket wear and unexpected failures.',
    ),
    AppTip(
      title: 'Lubricate chain after wet rides',
      description:
          'Water displaces lubricant and accelerates rust; relube after rain washing.',
    ),
    AppTip(
      title: 'Clean chain before lubrication',
      description:
          'Lube over grit forms abrasive paste. Clean first, then apply chain lube.',
    ),
    AppTip(
      title: 'Check brake pad thickness regularly',
      description:
          'Replace before minimum thickness to protect rotors and maintain stopping safety.',
    ),
    AppTip(
      title: 'Flush brake fluid on schedule',
      description:
          'Brake fluid absorbs moisture over time, reducing braking performance.',
    ),
    AppTip(
      title: 'Inspect brake hoses for cracks',
      description:
          'Aging rubber lines can fail under pressure; replace if deteriorated.',
    ),
    AppTip(
      title: 'Monitor tire tread depth',
      description:
          'Low tread reduces wet grip and increases puncture risk. Replace before legal minimum.',
    ),
    AppTip(
      title: 'Check tire age, not just tread',
      description:
          'Old tires harden and lose grip even with acceptable tread depth.',
    ),
    AppTip(
      title: 'Balance wheels after tire change',
      description:
          'Proper balancing improves stability and reduces vibration wear.',
    ),
    AppTip(
      title: 'Inspect wheel spokes and rims',
      description: 'Loose spokes or bent rims affect handling and safety.',
    ),
    AppTip(
      title: 'Test battery voltage periodically',
      description:
          'Early voltage drops help you replace weak batteries before roadside failure.',
    ),
    AppTip(
      title: 'Clean battery terminals',
      description:
          'Corrosion increases resistance and causes charging or starting issues.',
    ),
    AppTip(
      title: 'Check charging system output',
      description:
          'Confirm stator and regulator output if battery repeatedly drains.',
    ),
    AppTip(
      title: 'Inspect spark plugs',
      description:
          'Plug color and wear provide clues about combustion, fueling, and engine health.',
    ),
    AppTip(
      title: 'Replace air filter as needed',
      description:
          'Dirty filters reduce airflow and can raise fuel consumption.',
    ),
    AppTip(
      title: 'Inspect coolant level and condition',
      description:
          'Low or degraded coolant can cause overheating and engine damage.',
    ),
    AppTip(
      title: 'Flush coolant at interval',
      description:
          'Old coolant loses anti-corrosion additives and thermal efficiency.',
    ),
    AppTip(
      title: 'Check throttle cable free play',
      description:
          'Proper free play improves control and prevents unintended throttle opening.',
    ),
    AppTip(
      title: 'Lubricate control cables',
      description:
          'Smooth cable action reduces fatigue and prevents cable fraying.',
    ),
    AppTip(
      title: 'Inspect clutch adjustment',
      description:
          'Correct free play prevents clutch slip and improves shifting.',
    ),
    AppTip(
      title: 'Examine suspension seals',
      description:
          'Leaking fork or shock seals degrade handling and braking stability.',
    ),
    AppTip(
      title: 'Torque critical fasteners',
      description:
          'Use manufacturer torque specs for axle nuts, calipers, and handlebar clamps.',
    ),
    AppTip(
      title: 'Inspect steering head bearings',
      description:
          'Notchy bearings reduce control precision, especially at low speed.',
    ),
    AppTip(
      title: 'Check swingarm play',
      description:
          'Excess movement indicates bearing or bushing wear that affects tracking.',
    ),
    AppTip(
      title: 'Clean and protect electrical connectors',
      description:
          'Moisture and oxidation in connectors can cause intermittent faults.',
    ),
    AppTip(
      title: 'Inspect lights before rides',
      description:
          'Headlight, brake light, and indicators are critical for visibility and compliance.',
    ),
    AppTip(
      title: 'Replace worn wiper seals and gaskets',
      description:
          'Aging seals can cause leaks around covers, forks, and fuel systems.',
    ),
    AppTip(
      title: 'Watch for unusual noises',
      description:
          'New ticking, grinding, or rattling often signals issues early.',
    ),
    AppTip(
      title: 'Check for fluid leaks after parking',
      description:
          'Oil, coolant, or brake fluid spots should be diagnosed immediately.',
    ),
    AppTip(
      title: 'Keep service records detailed',
      description:
          'Log date, mileage, parts, and brand to simplify troubleshooting later.',
    ),
    AppTip(
      title: 'Use quality replacement parts',
      description:
          'Critical components like brakes and bearings should meet trusted standards.',
    ),
    AppTip(
      title: 'Do pre-ride T-CLOCS checks',
      description:
          'Tires, controls, lights, oil, chassis, and stand checks reduce breakdown risk.',
    ),
    AppTip(
      title: 'Warm engine gently',
      description:
          'Ride off smoothly after brief idle rather than revving aggressively when cold.',
    ),
    AppTip(
      title: 'Inspect exhaust mounts and leaks',
      description:
          'Loose exhaust hardware can cause vibration and performance issues.',
    ),
    AppTip(
      title: 'Service fork oil periodically',
      description:
          'Old fork oil degrades damping performance and front-end control.',
    ),
    AppTip(
      title: 'Maintain clean radiator fins',
      description:
          'Blocked fins reduce cooling efficiency and increase operating temperature.',
    ),
    AppTip(
      title: 'Recheck fasteners after major service',
      description:
          'After wheel, chain, or brake work, verify torque again after short ride.',
    ),
  ];
}
