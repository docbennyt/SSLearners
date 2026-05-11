import 'package:uuid/uuid.dart';

import '../models/answer.dart';
import 'hive_service.dart';

/// Repository providing CRUD operations for [Answer]s.
class AnswerRepository {
  final _uuid = const Uuid();

  List<Answer> getAllForQuestion(String questionId) {
    return HiveService.answersBox.values.where((a) => a.questionId == questionId).toList();
  }

  Future<String> add({required String questionId, required String text, required bool isCorrect}) async {
    final id = _uuid.v4();
    final answer = Answer(
      id: id,
      questionId: questionId,
      text: text,
      isCorrect: isCorrect,
    );
    await HiveService.answersBox.put(id, answer);
    return id;
  }

  Future<void> update(Answer answer) async {
    await HiveService.answersBox.put(answer.id, answer);
  }

  Future<void> delete(String id) async {
    await HiveService.answersBox.delete(id);
  }

  Answer? getById(String id) {
    return HiveService.answersBox.get(id);
  }
}