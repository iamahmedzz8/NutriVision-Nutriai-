
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class FoodSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const FoodSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      constraints: const BoxConstraints(
        minHeight: 50,
      ),
      decoration: BoxDecoration(
        color: context.nutriSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.nutriBorder,
        ),
      ),
      alignment: Alignment.center,

      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,

        builder: (context, value, child) {
          return TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            textAlign: TextAlign.start,

            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: context.nutriTextPrimary,
            ),

            decoration: InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,

              contentPadding:
              const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),

              prefixIcon: Icon(
                Icons.search_rounded,
                size: 20,
                color: context.nutriTextSecondary,
              ),

              prefixIconConstraints:
              const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),

              hintText: l10n.foodSearchHint,

              hintStyle: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: context.nutriTextSecondary,
              ),

              suffixIcon: value.text.isNotEmpty
                  ? IconButton(
                tooltip: l10n.clearSearch,
                onPressed: onClear,
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color:
                  context.nutriTextSecondary,
                ),
              )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
