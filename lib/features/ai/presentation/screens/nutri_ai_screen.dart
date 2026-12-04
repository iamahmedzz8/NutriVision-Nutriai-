import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/features/ai/presentation/cubit/nutri_ai_cubit.dart';
import 'package:nutrivision/features/ai/presentation/cubit/nutri_ai_state.dart';
import 'package:nutrivision/features/ai/presentation/widgets/nutri_ai_planning_state.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import 'ai_recommendations_screen.dart';
import 'ai_meal_plan_screen.dart';

class NutriAiScreen extends StatelessWidget {
  final bool isLoading;

  const NutriAiScreen({
    super.key,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: context.nutriBackground,
        body: const SafeArea(
          child: NutriAiPlanningState(),
        ),
      );
    }

    return BlocProvider<NutriAiCubit>(
      create: (_) => sl<NutriAiCubit>(),
      child: const _NutriAiView(),
    );
  }
}

class _NutriAiView extends StatefulWidget {
  const _NutriAiView();

  @override
  State<_NutriAiView> createState() => _NutriAiViewState();
}

class _NutriAiViewState extends State<_NutriAiView> {
  final TextEditingController _controller = TextEditingController();

  final ScrollController _scroll = ScrollController();

  void _send(String text) {
    final value = text.trim();
    final cubit = context.read<NutriAiCubit>();

    if (value.isEmpty || cubit.state.isLoading) return;

    _controller.clear();
    cubit.sendMessage(value);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;

      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final quickPrompts = [
      l10n.aiPromptToday,
      l10n.aiPromptHighProtein,
    ];

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            const _Header(),

            Expanded(
              child: BlocConsumer<NutriAiCubit, NutriAiState>(
                listenWhen: (previous, current) =>
                    previous.messages.length != current.messages.length ||
                    previous.status != current.status,
                listener: (_, _) => _scrollToEnd(),
                builder: (context, state) {
                  final showError = state.status == NutriAiStatus.failure &&
                      state.errorMessage != null;

                  final extra = (state.isLoading ? 1 : 0) + (showError ? 1 : 0);

                  return ListView.separated(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(
                      16, 8, 16, 8,
                    ),
                    itemCount: state.messages.length + extra,
                    separatorBuilder: (_, _) =>
                    const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      if (i < state.messages.length) {
                        return _MessageBlock(
                          message: state.messages[i],
                        );
                      }

                      if (state.isLoading) {
                        return const _TypingBubble();
                      }

                      return _ErrorBubble(
                        message: state.errorMessage!,
                        retryLabel: l10n.retry,
                        onRetry: () =>
                            context.read<NutriAiCubit>().retry(),
                      );
                    },
                  );
                },
              ),
            ),

            BlocBuilder<NutriAiCubit, NutriAiState>(
              buildWhen: (previous, current) =>
                  previous.isLoading != current.isLoading,
              builder: (context, state) => Column(
                children: [
                  _QuickPrompts(
                    prompts: quickPrompts,
                    enabled: !state.isLoading,
                    onTap: _send,
                  ),

                  _InputBar(
                    controller: _controller,
                    enabled: !state.isLoading,
                    onSend: _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20, 16, 20, 8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.nutriAI,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.lightText,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  l10n.aiAssistantSubtitle,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.aiPurple,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Tooltip(
            message: l10n.recommendations,
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                  const AiRecommendationsScreen(),
                ),
              ),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.aiPurple,
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          Tooltip(
            message: l10n.mealPlan,
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AiMealPlanScreen(),
                ),
              ),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.restaurant_menu_rounded,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBlock extends StatelessWidget {
  final ChatMessage message;

  const _MessageBlock({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: message.isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        _Bubble(
          text: message.text,
          isUser: message.isUser,
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const _Bubble({
    required this.text,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    final maxWidth =
        MediaQuery.sizeOf(context).width * 0.75;

    return Container(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: isUser
            ? AppColors.primary
            : AppColors.aiPurple.withValues(
          alpha: 0.12,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        textAlign: TextAlign.start,
        style: TextStyle(
          fontSize: 14,
          color: isUser
              ? Colors.white
              : AppColors.lightText,
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.aiPurple.withValues(
            alpha: 0.12,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.aiPurple,
          ),
        ),
      ),
    );
  }
}

class _ErrorBubble extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _ErrorBubble({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(
            alpha: 0.08,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.error.withValues(
              alpha: 0.3,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.error,
              ),
            ),

            const SizedBox(height: 6),

            GestureDetector(
              onTap: onRetry,
              child: Text(
                retryLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.aiPurple,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickPrompts extends StatelessWidget {
  final List<String> prompts;
  final bool enabled;
  final ValueChanged<String> onTap;

  const _QuickPrompts({
    required this.prompts,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16, 4, 16, 8,
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final prompt in prompts)
            ActionChip(
              label: Text(
                prompt,
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor:
              AppColors.lightSurface,
              side: const BorderSide(
                color: AppColors.lightBorder,
              ),
              onPressed: enabled ? () => onTap(prompt) : null,
            ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onSend;

  const _InputBar({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16, 0, 16, 12,
      ),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          16, 4, 6, 4,
        ),
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.lightBorder,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: enabled,
                onSubmitted: onSend,
                textInputAction: TextInputAction.send,
                textAlign: TextAlign.start,
                decoration: InputDecoration(
                  hintText: l10n.askNutriAI,
                  border: InputBorder.none,
                ),
              ),
            ),

            Tooltip(
              message: l10n.sendMessage,
              child: GestureDetector(
                onTap: enabled ? () => onSend(controller.text) : null,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.aiPurple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_upward,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
