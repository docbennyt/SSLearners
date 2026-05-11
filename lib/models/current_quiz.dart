import 'package:hive/hive.dart';

part 'current_quiz.g.dart';

/// Type of quiz session (simulation or practice), used to restore the correct screen.
@HiveType(typeId: 4)
enum QuizType {
  @HiveField(0)
  simulation,
  @HiveField(1)
  practice,
}

/// Persistent representation of an ongoing quiz. Stored in Hive to support resuming if the app
/// is closed mid‑quiz. The [questionIds] list preserves the order of questions. [answers] is a
/// mapping from question id to selected answer id. [currentIndex] points to the next question to
/// present. [startTime] and [durationSeconds] allow computing remaining time on resume.
@HiveType(typeId: 5)
class CurrentQuiz extends HiveObject {
  @HiveField(0)
  final List<String> questionIds;
  @HiveField(1)
  final Map<String, String> answers;
  @HiveField(2)
  int currentIndex;
  @HiveField(3)
  final DateTime startTime;
  @HiveField(4)
  final int durationSeconds;
  @HiveField(5)
  final QuizType type;

  CurrentQuiz({
    required this.questionIds,
    required this.answers,
    required this.currentIndex,
    required this.startTime,
    required this.durationSeconds,
    required this.type,
  });

  /// Calculates the end time of the quiz.
  DateTime get endTime => startTime.add(Duration(seconds: durationSeconds));

  /// Returns remaining seconds from now. Can be negative if time has expired.
  int get remainingSeconds => endTime.difference(DateTime.now()).inSeconds;
}