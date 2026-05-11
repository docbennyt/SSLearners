import 'package:hive/hive.dart';

import 'question.dart';

part 'user_progress.g.dart';

/// Tracks a student's performance across different categories to
/// prioritise weaker areas. For each [QuestionCategory] we record the
/// number of attempts and number of incorrect answers. This enables
/// generating practice sessions that focus on topics where the student
/// struggles.
@HiveType(typeId: 3)
class UserProgress extends HiveObject {
  @HiveField(0)
  final Map<QuestionCategory, int> attempts;

  @HiveField(1)
  final Map<QuestionCategory, int> failures;

  /// Tracks how many times each question has been answered incorrectly. Keyed by questionId.
  @HiveField(2)
  final Map<String, int> questionFailures;

  UserProgress({Map<QuestionCategory, int>? attempts, Map<QuestionCategory, int>? failures})
      : attempts = attempts ?? {},
        failures = failures ?? {},
        questionFailures = {};

  /// Records the outcome of answering a question.
  void recordResult(Question question, bool correct) {
    final category = question.category;
    attempts[category] = (attempts[category] ?? 0) + 1;
    if (!correct) {
      failures[category] = (failures[category] ?? 0) + 1;
      // update question specific failure count
      questionFailures[question.id] = (questionFailures[question.id] ?? 0) + 1;
    }
    save();
  }

  /// Calculates the failure rate for each category.
  Map<QuestionCategory, double> get failureRates {
    final Map<QuestionCategory, double> rates = {};
    for (final category in QuestionCategory.values) {
      final a = attempts[category] ?? 0;
      final f = failures[category] ?? 0;
      rates[category] = a == 0 ? 0 : f / a;
    }
    return rates;
  }
}