import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../../../core/di/injection_container.dart';
import '../../home/presentation/screens/main_navigation_screen.dart';
import '../widgets/body_info_step.dart';
import '../widgets/goals_step.dart';
import '../widgets/personalization_button.dart';
import 'cubit/personalization_cubit.dart';
import 'cubit/personalization_state.dart';

class PersonalizationScreen extends StatelessWidget {
  const PersonalizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PersonalizationCubit>()..load(),
      child: const _PersonalizationView(),
    );
  }
}

class _PersonalizationView extends StatelessWidget {
  const _PersonalizationView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<PersonalizationCubit, PersonalizationState>(
      listenWhen: (p, c) =>
      p.status != c.status && c.status == PersonalizationStatus.completed,
      listener: (context, state) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainNavigationScreen(),
          ),
        );
      },
      builder: (context, state) {
        final cubit = context.read<PersonalizationCubit>();

        // Reading the profile: spinner, or Retry (never assume "new user")
        if (state.status == PersonalizationStatus.loading ||
            state.status == PersonalizationStatus.saving ||
            state.status == PersonalizationStatus.completed) {
          return PopScope(
            canPop: false,
            child: Scaffold(
              backgroundColor: context.nutriBackground,
              body: Center(
                child: CircularProgressIndicator(
                  color: context.nutriPrimary,
                ),
              ),
            ),
          );
        }
        if (state.status == PersonalizationStatus.loadFailed) {
          return Scaffold(
            backgroundColor: context.nutriBackground,
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.persLoadError,
                      style: TextStyle(
                          fontSize: 15, color: context.nutriTextPrimary),
                    ),
                    const SizedBox(height: 16),
                    PersonalizationButton(
                      label: l10n.persRetry,
                      onPressed: cubit.load,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final isStep1 = state.step == 0;

        return PopScope(
          canPop: isStep1,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) cubit.back();
          },
          child: Scaffold(
            backgroundColor: context.nutriBackground,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (!isStep1) ...[
                          _BackButton(onTap: cubit.back),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isStep1
                                    ? l10n.persBodyInfoTitle
                                    : l10n.persGoalsTitle,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: context.nutriTextPrimary,
                                ),
                              ),
                              Text(
                                l10n.persStep(state.step + 1, 2),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.nutriTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ProgressBar(current: state.step),
                    const SizedBox(height: 16),
                    isStep1 ? const BodyInfoStep() : const GoalsStep(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.nutriSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: context.nutriBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            Icons.arrow_back_ios_new,
            size: 16,
            color: context.nutriTextPrimary,
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int current;
  const _ProgressBar({required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(2, (i) {
        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsetsDirectional.only(end: i == 0 ? 8 : 0),
            decoration: BoxDecoration(
              color: i <= current ? context.nutriPrimary : context.nutriBorder,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}