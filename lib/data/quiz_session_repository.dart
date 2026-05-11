import 'dart:math';

import '../models/current_quiz.dart';
import '../models/question.dart';
import 'hive_service.dart';
import 'package:collection/collection.dart';

/// Repository managing the lifecycle of a quiz session. Stores the current
/// quiz in Hive so it can be resumed after app restarts.
class QuizSessionRepository {
  static const _boxKey = 'session';

  CurrentQuiz? getCurrentQuiz() {
    return HiveService.currentQuizBox.get(_boxKey);
  }

  Future<CurrentQuiz> startSimulationQuiz({required List<Question> questions, int durationSeconds = 2400}) async {
    // pick up to 40 random questions
    final random = Random();
    final shuffled = List<Question>.from(questions)..shuffle(random);
    final selected = shuffled.take(40).toList();
    final ids = selected.map((q) => q.id).toList();
    final quiz = CurrentQuiz(
      questionIds: ids,
      answers: {},
      currentIndex: 0,
      startTime: DateTime.now(),
      durationSeconds: durationSeconds,
      type: QuizType.simulation,
    );
    await HiveService.currentQuizBox.put(_boxKey, quiz);
    return quiz;
  }

  Future<CurrentQuiz> startPracticeQuiz({required List<Question> questions, required Map<String, int> questionFailures, int count = 20, int durationSeconds = 1200}) async {
    // Weighted random selection based on failure counts
    final List<Question> pool = List<Question>.from(questions);
    // compute weights
    final weights = pool.map((q) {
      final f = questionFailures[q.id] ?? 0;
      return 1 + (f * 0.5);
    }).toList();
    final selectedIds = <String>[];
    final random = Random();
    // sample without replacement
    final available = List<Question>.from(pool);
    final availableWeights = List<double>.from(weights);
    final n = min(count, pool.length);
    for (int i = 0; i < n; i++) {
      final totalWeight = availableWeights.reduce((a, b) => a + b);
      final r = random.nextDouble() * totalWeight;
      double cumulative = 0;
      int chosenIndex = 0;
      for (int j = 0; j < available.length; j++) {
        cumulative += availableWeights[j];
        if (r <= cumulative) {
          chosenIndex = j;
          break;
        }
      }
      final chosen = available.removeAt(chosenIndex);
      availableWeights.removeAt(chosenIndex);
      selectedIds.add(chosen.id);
    }
    final quiz = CurrentQuiz(
      questionIds: selectedIds,
      answers: {},
      currentIndex: 0,
      startTime: DateTime.now(),
      durationSeconds: durationSeconds,
      type: QuizType.practice,
    );
    await HiveService.currentQuizBox.put(_boxKey, quiz);
    return quiz;
  }

  Future<void> updateAnswer(String questionId, String answerId) async {
    final quiz = getCurrentQuiz();
    if (quiz == null) return;
    quiz.answers[questionId] = answerId;
    await quiz.save();
  }

  Future<void> advance() async {
    final quiz = getCurrentQuiz();
    if (quiz == null) return;
    if (quiz.currentIndex < quiz.questionIds.length - 1) {
      quiz.currentIndex++;
      await quiz.save();
    }
  }

  Future<void> clear() async {
    await HiveService.currentQuizBox.delete(_boxKey);
  }
}