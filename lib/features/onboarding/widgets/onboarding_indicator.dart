import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';

class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({super.key, required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        final isActive = index == currentIndex;
        return Container(
          margin: const EdgeInsets.only(right: 4),
          width: isActive ? 22 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.lightBorder,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}