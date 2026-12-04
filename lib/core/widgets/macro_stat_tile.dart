
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class MacroStatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const MacroStatTile({
    super.key,
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: 58,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color:
                valueColor ?? context.nutriTextPrimary,
                height: 1.25,
              ),
            ),
          ),

          const SizedBox(height: 2),

          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: context.nutriTextSecondary,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
