import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/ai_repository.dart';
import 'nutri_ai_state.dart';

class NutriAiCubit extends Cubit<NutriAiState> {
  final AiRepository _repository;

  NutriAiCubit(this._repository) : super(const NutriAiState());

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    final withUserMessage = [
      ...state.messages,
      ChatMessage(text: trimmed, isUser: true),
    ];

    emit(state.copyWith(
      status: NutriAiStatus.loading,
      messages: withUserMessage,
      clearError: true,
    ));

    try {
      final reply = await _repository.sendMessage(message: trimmed);
      emit(state.copyWith(
        status: NutriAiStatus.success,
        messages: [
          ...withUserMessage,
          ChatMessage(text: reply, isUser: false),
        ],
      ));
    } catch (_) {
      emit(state.copyWith(
        status: NutriAiStatus.failure,
        errorMessage: 'Could not get a reply. Try again.',
      ));
    }
  }

  Future<void> retry() async {
    if (state.isLoading || state.messages.isEmpty) return;

    final last = state.messages.last;
    if (!last.isUser) return;

    emit(state.copyWith(status: NutriAiStatus.loading, clearError: true));

    try {
      final reply = await _repository.sendMessage(message: last.text);
      emit(state.copyWith(
        status: NutriAiStatus.success,
        messages: [
          ...state.messages,
          ChatMessage(text: reply, isUser: false),
        ],
      ));
    } catch (_) {
      emit(state.copyWith(
        status: NutriAiStatus.failure,
        errorMessage: 'Could not get a reply. Try again.',
      ));
    }
  }

  Future<void> generatePlan(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    emit(state.copyWith(status: NutriAiStatus.loading, clearError: true));

    try {
      final plan = await _repository.generateMealPlan(prompt: trimmed);
      emit(state.copyWith(status: NutriAiStatus.success, plan: plan));
    } catch (_) {
      emit(state.copyWith(
        status: NutriAiStatus.failure,
        errorMessage: 'Could not generate a plan. Try again.',
      ));
    }
  }
}
