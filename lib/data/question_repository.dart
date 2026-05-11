import 'package:uuid/uuid.dart';

import '../models/question.dart';
import 'hive_service.dart';

/// Repository providing CRUD operations for [Question]s.
class QuestionRepository {
  final _uuid = const Uuid();

  /// Returns all questions.
  List<Question> getAll() {
    return HiveService.questionsBox.values.toList();
  }

  /// Adds a new [Question] and returns its generated id.
  Future<String> add({required String text, String? imagePath, required QuestionCategory category, required int difficulty, required String correctAnswerId}) async {
    final id = _uuid.v4();
    final question = Question(
      id: id,
      text: text,
      imagePath: imagePath,
      category: category,
      difficulty: difficulty,
      correctAnswerId: correctAnswerId,
    );
    await HiveService.questionsBox.put(id, question);
    return id;
  }

  /// Updates an existing [Question].
  Future<void> update(Question question) async {
    await HiveService.questionsBox.put(question.id, question);
  }

  /// Deletes a question by id along with its answers.
  Future<void> delete(String id) async {
    await HiveService.questionsBox.delete(id);
  }

  Question? getById(String id) {
    return HiveService.questionsBox.get(id);
  }
}