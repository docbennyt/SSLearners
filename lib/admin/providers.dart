import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/question_repository.dart';
import '../data/answer_repository.dart';
import '../data/settings_repository.dart';
import '../models/question.dart';
import '../models/answer.dart';

/// Provide repositories to widgets.
final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  return QuestionRepository();
});

final answerRepositoryProvider = Provider<AnswerRepository>((ref) {
  return AnswerRepository();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

// Provide the progress repository. Can be used across admin and practice screens.
final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository();
});

/// StateNotifier for managing list of questions.
class QuestionsNotifier extends StateNotifier<List<Question>> {
  QuestionsNotifier(this.ref) : super([]) {
    _load();
  }
  final Ref ref;

  Future<void> _load() async {
    final repo = ref.read(questionRepositoryProvider);
    state = repo.getAll();
  }

  Future<void> addQuestion({required String text, String? imagePath, required QuestionCategory category, required int difficulty, required String correctAnswerId}) async {
    final repo = ref.read(questionRepositoryProvider);
    final id = await repo.add(
      text: text,
      imagePath: imagePath,
      category: category,
      difficulty: difficulty,
      correctAnswerId: correctAnswerId,
    );
    final q = repo.getById(id);
    if (q != null) {
      state = [...state, q];
    }
  }

  Future<void> updateQuestion(Question question) async {
    final repo = ref.read(questionRepositoryProvider);
    await repo.update(question);
    state = [for (final q in state) if (q.id == question.id) question else q];
  }

  Future<void> deleteQuestion(String id) async {
    final repo = ref.read(questionRepositoryProvider);
    await repo.delete(id);
    state = state.where((q) => q.id != id).toList();
  }
}

final questionsProvider = StateNotifierProvider<QuestionsNotifier, List<Question>>((ref) {
  return QuestionsNotifier(ref);
});

/// Provider for currently selected question id.
final selectedQuestionIdProvider = StateProvider<String?>((ref) => null);

/// Provider for answers of selected question.
final answersForSelectedQuestionProvider = Provider<List<Answer>>((ref) {
  final selectedId = ref.watch(selectedQuestionIdProvider);
  final repo = ref.read(answerRepositoryProvider);
  if (selectedId != null) {
    return repo.getAllForQuestion(selectedId);
  }
  return [];
});