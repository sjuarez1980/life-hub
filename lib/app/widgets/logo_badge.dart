import 'package:life_hub/app/theme/app_typography.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/cowhide_accent.dart';
import 'package:material_ui/material_ui.dart';

/// The round monogram badge at the top of the side menu, sitting on a
/// cowhide-print band.
class LogoBadge extends StatelessWidget {
  const LogoBadge({
    super.key,
    this.initial = 'W',
    this.diameter = 88,
    this.bandHeight = 120,
  });

  final String initial;
  final double diameter;
  final double bandHeight;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerColors.of(context);
    return Semantics(
      label: 'The Life Hub',
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        height: bandHeight,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            alignment: Alignment.center,
            children: [
              CowhideAccent(
                width: constraints.maxWidth,
                height: bandHeight,
                borderRadius: 0,
                seed: 11,
              ),
              Container(
                width: diameter,
                height: diameter,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: planner.menu,
                  shape: BoxShape.circle,
                  border: Border.all(color: planner.blush, width: 3),
                ),
                child: Text(
                  initial,
                  style: TextStyle(
                    fontFamily: AppFonts.script,
                    fontSize: diameter * 0.55,
                    height: 1.1,
                    color: planner.onMenu,
                  ),
                  textScaler: TextScaler.noScaling,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
