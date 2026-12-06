
import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_state.dart';

class HomeGoalsStatusCard extends StatelessWidget {
  final HomeGoalsStatus status;
  final VoidCallback onRetry;

  const HomeGoalsStatusCard({
    super.key,
    required this.status,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final arabic =
        Localizations.localeOf(context).languageCode == 'ar';

    if (status == HomeGoalsStatus.available) {
      return const SizedBox.shrink();
    }

    final String message = switch (status) {
      HomeGoalsStatus.loading => arabic
          ? 'جاري تحميل أهدافك الغذائية...'
          : 'Loading your nutrition goals...',

      HomeGoalsStatus.unavailable => arabic
          ? 'لم تحدد أهدافك الغذائية بعد. يتم عرض استهلاكك الفعلي فقط.'
          : 'No nutrition goals set. Showing your recorded intake.',

      HomeGoalsStatus.error => arabic
          ? 'تعذر تحميل أهدافك الغذائية. لا يزال بإمكانك تسجيل الوجبات والمياه.'
          : 'Unable to load nutrition goals. You can still record meals and water.',

      HomeGoalsStatus.available => '',
    };

    final IconData icon = switch (status) {
      HomeGoalsStatus.loading => Icons.sync_rounded,
      HomeGoalsStatus.unavailable => Icons.flag_outlined,
      HomeGoalsStatus.error => Icons.error_outline,
      HomeGoalsStatus.available => Icons.check_circle_outline,
    };

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.nutriBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: context.nutriTextSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13,
                    height: 1.5,
                    color: context.nutriTextSecondary,
                  ),
                ),
                if (status == HomeGoalsStatus.error)
                  TextButton(
                    onPressed: onRetry,
                    child: Text(
                      arabic ? 'إعادة المحاولة' : 'Retry',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
