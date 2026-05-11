import 'package:hive/hive.dart';

part 'answer.g.dart';

/// Model representing a possible answer to a [Question].
@HiveType(typeId: 2)
class Answer extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String questionId;

  @HiveField(2)
  final String text;

  @HiveField(3)
  final bool isCorrect;

  Answer({
    required this.id,
    required this.questionId,
    required this.text,
    required this.isCorrect,
  });

  Answer copyWith({
    String? id,
    String? questionId,
    String? text,
    bool? isCorrect,
  }) {
    return Answer(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      text: text ?? this.text,
      isCorrect: isCorrect ?? this.isCorrect,
    );
  }
}