import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/question.dart';
import '../models/answer.dart';
import '../models/user_progress.dart';
import '../models/current_quiz.dart';

/// Handles initialization and management of Hive boxes.
class HiveService {
  static const String questionsBoxName = 'questionsBox';
  static const String answersBoxName = 'answersBox';
  static const String progressBoxName = 'progressBox';
  static const String currentQuizBoxName = 'currentQuizBox';
  static const String settingsBoxName = 'settingsBox';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(QuestionCategoryAdapter());
    Hive.registerAdapter(QuestionAdapter());
    Hive.registerAdapter(AnswerAdapter());
    Hive.registerAdapter(UserProgressAdapter());
    Hive.registerAdapter(QuizTypeAdapter());
    Hive.registerAdapter(CurrentQuizAdapter());
    // open boxes
    await Hive.openBox<Question>(questionsBoxName);
    await Hive.openBox<Answer>(answersBoxName);
    await Hive.openBox<UserProgress>(progressBoxName);
    await Hive.openBox<CurrentQuiz>(currentQuizBoxName);
    await Hive.openBox(settingsBoxName);
  }

  static Box<Question> get questionsBox => Hive.box<Question>(questionsBoxName);
  static Box<Answer> get answersBox => Hive.box<Answer>(answersBoxName);
  static Box<UserProgress> get progressBox => Hive.box<UserProgress>(progressBoxName);

  static Box<CurrentQuiz> get currentQuizBox => Hive.box<CurrentQuiz>(currentQuizBoxName);

  static Box get settingsBox => Hive.box(settingsBoxName);
}