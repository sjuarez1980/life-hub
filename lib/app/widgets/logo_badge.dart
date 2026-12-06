import 'package:life_hub/app/theme/app_typography.dart';
import 'package:life_hub/app/theme/planner_colors.dart';
import 'package:life_hub/app/widgets/cowhide_accent.dart';
import 'package:material_ui/material_ui.dart';

/// The round "LH" monogram badge (The Life Hub) at the top of the side
/// menu and the sign-in screens, sitting on a cowhide-print band.
class LogoBadge extends StatelessWidget {
  const LogoBadge({
    super.key,
    this.initial = 'LH',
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
                // Several letters shrink to fit inside the ring.
                padding: EdgeInsets.symmetric(horizontal: diameter * 0.07),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    initial,
                    maxLines: 1,
                    // The same script face as the page titles; a little
                    // spacing keeps the joined capitals of LH apart.
                    style: TextStyle(
                      fontFamily: AppFonts.script,
                      fontSize: diameter * 0.55,
                      letterSpacing: initial.length > 1 ? diameter * 0.01 : 0,
                      height: 1.1,
                      color: planner.onMenu,
                    ),
                    textScaler: TextScaler.noScaling,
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
