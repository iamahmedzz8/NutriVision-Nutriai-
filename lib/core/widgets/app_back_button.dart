
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class AppBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final bool showBorder;

  const AppBackButton({
    super.key,
    this.onTap,
    this.backgroundColor,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final isRtl =
        Directionality.of(context) == TextDirection.rtl;

    return Tooltip(
      message: l10n.back,
      child: Material(
        color: backgroundColor ?? context.nutriSurface,
        borderRadius: BorderRadius.circular(14),

        child: InkWell(
          onTap: onTap ??
                  () => Navigator.maybePop(context),

          borderRadius: BorderRadius.circular(14),

          child: Container(
            width: 44,
            height: 43,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),

              border: showBorder
                  ? Border.all(
                color: context.nutriBorder,
              )
                  : null,
            ),

            alignment: Alignment.center,

            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Icon(
                isRtl
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded,
                size: 26,
                color: context.nutriTextPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
