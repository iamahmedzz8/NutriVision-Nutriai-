
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/features/ai/presentation/widgets/nutri_ai_planning_state.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import 'ai_meal_plan_screen.dart';
import 'ai_recommendations_screen.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final List<MealSuggestion> meals;

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.meals = const [],
  });
}

class MealSuggestion {
  final String name;
  final int kcal;
  final int protein;
  final String emoji;

  const MealSuggestion({
    required this.name,
    required this.kcal,
    required this.protein,
    required this.emoji,
  });
}

class NutriAiScreen extends StatefulWidget {
  final bool isLoading;

  const NutriAiScreen({
    super.key,
    this.isLoading = false,
  });

  @override
  State<NutriAiScreen> createState() =>
      _NutriAiScreenState();
}

class _NutriAiScreenState extends State<NutriAiScreen> {
  final TextEditingController _controller =
  TextEditingController();

  final ScrollController _scroll = ScrollController();

  // User messages must remain in their original language.
  final List<ChatMessage> _messages = [];

  // Localized mock conversation.
  // Replace with Bloc state when the AI API is ready.
  List<ChatMessage> _demoMessages(
      AppLocalizations l10n,
      ) {
    return [
      ChatMessage(
        text: l10n.aiDemoUserMessage,
        isUser: true,
      ),
      ChatMessage(
        text: l10n.aiDemoAssistantMessage,
        isUser: false,
        meals: [
          MealSuggestion(
            name: l10n.grilledChickenBowl,
            kcal: 480,
            protein: 52,
            emoji: '🍗',
          ),
          MealSuggestion(
            name: l10n.tunaPotatoBowl,
            kcal: 420,
            protein: 45,
            emoji: '🐟',
          ),
          MealSuggestion(
            name: l10n.turkeyRiceBowl,
            kcal: 460,
            protein: 48,
            emoji: '🥣',
          ),
        ],
      ),
    ];
  }

  void _send(String text) {
    final value = text.trim();

    if (value.isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(
          text: value,
          isUser: true,
        ),
      );
    });

    _controller.clear();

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

    final messages = [
      ..._demoMessages(l10n),
      ..._messages,
    ];

    final quickPrompts = [
      l10n.aiPromptToday,
      l10n.aiPromptHighProtein,
    ];

    if (widget.isLoading) {
      return Scaffold(
        backgroundColor: context.nutriBackground,
        body: const SafeArea(
          child: NutriAiPlanningState(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            const _Header(),

            Expanded(
              child: ListView.separated(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(
                  16, 8, 16, 8,
                ),
                itemCount: messages.length,
                separatorBuilder: (_, _) =>
                const SizedBox(height: 10),
                itemBuilder: (_, i) => _MessageBlock(
                  message: messages[i],
                ),
              ),
            ),

            _QuickPrompts(
              prompts: quickPrompts,
              onTap: _send,
            ),

            _InputBar(
              controller: _controller,
              onSend: _send,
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

        for (final meal in message.meals) ...[
          const SizedBox(height: 10),
          _MealSuggestionCard(meal: meal),
        ],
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

class _MealSuggestionCard extends StatelessWidget {
  final MealSuggestion meal;

  const _MealSuggestionCard({
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          // Meal icon
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.aiPurple.withValues(
                alpha: 0.12,
              ),
              borderRadius:
              BorderRadius.circular(12),
            ),
            child: Text(
              meal.emoji,
              style: const TextStyle(fontSize: 22),
            ),
          ),

          const SizedBox(width: 12),

          // Meal information
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightText,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  '${l10n.calorieAmount(meal.kcal)}'
                      ' · '
                      '${l10n.proteinAmount(meal.protein)}',
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),

                const SizedBox(height: 8),

                // Meal actions
                Row(
                  children: [
                    Expanded(
                      child: _SmallButton(
                        label: l10n.viewRecipe,
                        background:
                        AppColors.aiPurple.withValues(
                          alpha: 0.12,
                        ),
                        foreground: AppColors.aiPurple,
                        onTap: () {},
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: _SmallButton(
                        label: l10n.addToMealPlan,
                        background: AppColors.primary,
                        foreground: Colors.white,
                        onTap: () =>
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                const AiMealPlanScreen(),
                              ),
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  const _SmallButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 34,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 8,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickPrompts extends StatelessWidget {
  final List<String> prompts;
  final ValueChanged<String> onTap;

  const _QuickPrompts({
    required this.prompts,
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
              onPressed: () => onTap(prompt),
            ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSend;

  const _InputBar({
    required this.controller,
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
                onTap: () => onSend(controller.text),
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
