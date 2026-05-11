import 'package:hive/hive.dart';

part 'question.g.dart';

/// Categories of driving test questions.
@HiveType(typeId: 0)
enum QuestionCategory {
  @HiveField(0)
  roadRules,
  @HiveField(1)
  roadSigns,
  @HiveField(2)
  vehicleControls,
  @HiveField(3)
  safety,
  @HiveField(4)
  general,
}

/// Model representing a driving test question.
///
/// Each question has a unique [id], textual [text], an optional [imagePath]
/// referencing a local asset, a [category] and [difficulty] ranking
/// between 1 (easiest) and 5 (hardest). The [correctAnswerId] links to
/// an [Answer] stored separately.
@HiveType(typeId: 1)
class Question extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final String? imagePath;

  @HiveField(3)
  final QuestionCategory category;

  @HiveField(4)
  final int difficulty;

  @HiveField(5)
  final String correctAnswerId;

  Question({
    required this.id,
    required this.text,
    this.imagePath,
    required this.category,
    required this.difficulty,
    required this.correctAnswerId,
  });

  Question copyWith({
    String? id,
    String? text,
    String? imagePath,
    QuestionCategory? category,
    int? difficulty,
    String? correctAnswerId,
  }) {
    return Question(
      id: id ?? this.id,
      text: text ?? this.text,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      correctAnswerId: correctAnswerId ?? this.correctAnswerId,
    );
  }
}