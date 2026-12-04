
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.currentStep,
    this.totalSteps = 5,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final isDone = index < currentStep;

        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsetsDirectional.only(
              end: index == totalSteps - 1 ? 0 : 6,
            ),
            decoration: BoxDecoration(
              color: isDone
                  ? AppColors.primary
                  : AppColors.lightBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
