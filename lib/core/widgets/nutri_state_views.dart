
import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/core/widgets/nutri_card.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class NutriEmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const NutriEmptyState({
    super.key,
    required this.emoji,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 32,
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: context.nutriIconTint,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 42),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: context.nutriTextPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: context.nutriTextSecondary,
              ),
            ),

            if (actionLabel != null &&
                onAction != null) ...[
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.nutriPrimary,
                  foregroundColor: context.nutriOnPrimary,
                  minimumSize: const Size(140, 48),
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  actionLabel!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NutriLoadingState extends StatelessWidget {
  final int itemCount;

  const NutriLoadingState({
    super.key,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final skeletonColor = context.isDarkMode
        ? AppColors.darkBorder
        : AppColors.figmaBorder.withValues(
      alpha: 0.7,
    );

    return Semantics(
      label: l10n.loading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          children: List.generate(
            itemCount < 0 ? 0 : itemCount,
                (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom:
                  index == itemCount - 1 ? 0 : 12,
                ),

                child: NutriCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: skeletonColor,
                          borderRadius:
                          BorderRadius.circular(
                            15.68,
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 160,
                              height: 12,
                              decoration: BoxDecoration(
                                color: skeletonColor,
                                borderRadius:
                                BorderRadius.circular(
                                  6,
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            Container(
                              width: 100,
                              height: 10,
                              decoration: BoxDecoration(
                                color: skeletonColor,
                                borderRadius:
                                BorderRadius.circular(
                                  5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class NutriErrorState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onGoBack;

  const NutriErrorState({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    required this.onRetry,
    this.onGoBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final displayTitle =
    title == 'Something went wrong'
        ? l10n.somethingWentWrong
        : title;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 32,
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: context.nutriIconTint,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                '📡',
                style: TextStyle(fontSize: 42),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              displayTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: context.nutriTextPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: context.nutriTextSecondary,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.nutriPrimary,
                foregroundColor: context.nutriOnPrimary,
                minimumSize: const Size(120, 48),
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),
              child: Text(
                l10n.retry,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            if (onGoBack != null) ...[
              const SizedBox(height: 12),

              TextButton(
                onPressed: onGoBack,
                child: Text(
                  l10n.goBack,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.nutriTextSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
