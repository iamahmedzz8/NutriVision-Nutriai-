
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class NutriAiPlanningState extends StatefulWidget {
  const NutriAiPlanningState({super.key});

  @override
  State<NutriAiPlanningState> createState() =>
      _NutriAiPlanningStateState();
}

class _NutriAiPlanningStateState
    extends State<NutriAiPlanningState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
  AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.maybeOf(context)
        ?.disableAnimations ??
        false) {
      _pulse.stop();
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final skeleton = context.isDarkMode
        ? AppColors.darkBorder
        : const Color(0xFFEDE9E1);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        18, 30, 18, 24,
      ),
      children: [
        // Header
        Text(
          l10n.nutriAI,
          textAlign: TextAlign.start,
          style: TextStyle(
            color: context.nutriTextPrimary,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 3),

        Semantics(
          liveRegion: true,
          child: Text(
            '✦ ${l10n.aiThinking}',
            textAlign: TextAlign.start,
            style: const TextStyle(
              color: AppColors.aiPurple,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(height: 12),

        Text(
          l10n.creatingMealPlan,
          textAlign: TextAlign.start,
          style: TextStyle(
            color: context.nutriTextSecondary,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 12),

        // Animated skeleton cards
        for (var i = 0; i < 3; i++) ...[
          ExcludeSemantics(
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                return Opacity(
                  opacity: 0.55 + 0.45 * _pulse.value,
                  child: child,
                );
              },
              child: Container(
                height: 72,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: context.nutriSurface,
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 51,
                      height: 51,
                      decoration: BoxDecoration(
                        color: skeleton,
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                    ),

                    const SizedBox(width: 11),

                    Expanded(
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 146,
                            height: 11,
                            decoration: BoxDecoration(
                              color: skeleton,
                              borderRadius:
                              BorderRadius.circular(6),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Container(
                            width: 92,
                            height: 10,
                            decoration: BoxDecoration(
                              color: skeleton,
                              borderRadius:
                              BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 11),
        ],
      ],
    );
  }
}
