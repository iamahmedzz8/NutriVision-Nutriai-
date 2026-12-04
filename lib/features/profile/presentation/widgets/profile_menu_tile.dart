import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class ProfileMenuTile extends StatelessWidget {
  final String? icon;
  final IconData? iconData;
  final String label;
  final String? value;
  final VoidCallback onTap;

  const ProfileMenuTile({
    super.key,
    this.icon,
    this.iconData,
    required this.label,
    this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 45,
        child: Row(
          children: [
            Container(
              width: 33,
              height: 33,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.nutriIconTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: iconData != null
                  ? Icon(iconData, color: context.nutriTextPrimary, size: 18)
                  : Text(icon ?? '', style: const TextStyle(fontSize: 17)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: context.nutriTextPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (value != null) ...[
              Text(
                value!,
                style: TextStyle(
                  color: context.nutriTextSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 5),
            ],
            Icon(
              Icons.chevron_right_rounded,
              color: context.nutriTextSecondary,
              size: 18,
            ),
            const SizedBox(width: 1),
          ],
        ),
      ),
    );
  }
}
