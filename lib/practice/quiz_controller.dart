import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../data/quiz_session_repository.dart';
import '../data/question_repository.dart';
import '../data/answer_repository.dart';
import '../models/question.dart';
import '../models/answer.dart';
import '../models/current_quiz.dart';

/// Represents the state of an ongoing quiz.
class QuizState {
  final CurrentQuiz? currentQuiz;
  final List<Question> questions;
  final int remainingSeconds;
  final bool isFinished;

  QuizState({required this.currentQuiz, required this.questions, required this.remainingSeconds, required this.isFinished});
}

/// Controller for managing quiz sessions. It exposes a [QuizState] and
/// periodically updates the timer.
class QuizController extends StateNotifier<QuizState> {
  QuizController(this.ref) : super(QuizState(currentQuiz: null, questions: [], remainingSeconds: 0, isFinished: false)) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  final Ref ref;
  Timer? _timer;

  /// Starts a VID simulation quiz by selecting random questions and setting the timer.
  Future<void> startSimulation() async {
    final questionRepo = ref.read(questionRepositoryProvider);
    final questions = questionRepo.getAll();
    final sessionRepo = QuizSessionRepository();
    final currentQuiz = await sessionRepo.startSimulationQuiz(questions: questions);
    final loadedQuestions = currentQuiz.questionIds.map((id) => questionRepo.getById(id)!).toList();
    state = QuizState(
      currentQuiz: currentQuiz,
      questions: loadedQuestions,
      remainingSeconds: currentQuiz.remainingSeconds,
      isFinished: false,
    );
  }

  /// Starts a practice quiz using weighted selection based on question failures and optional category filtering.
  Future<void> startPractice({List<Question>? filteredQuestions, required Map<String, int> questionFailures}) async {
    final questionRepo = ref.read(questionRepositoryProvider);
    final pool = filteredQuestions ?? questionRepo.getAll();
    final sessionRepo = QuizSessionRepository();
    final currentQuiz = await sessionRepo.startPracticeQuiz(questions: pool, questionFailures: questionFailures);
    final loadedQuestions = currentQuiz.questionIds.map((id) => questionRepo.getById(id)!).toList();
    state = QuizState(
      currentQuiz: currentQuiz,
      questions: loadedQuestions,
      remainingSeconds: currentQuiz.remainingSeconds,
      isFinished: false,
    );
  }

  /// Loads an existing quiz session from Hive if available.
  void resume() {
    final sessionRepo = QuizSessionRepository();
    final currentQuiz = sessionRepo.getCurrentQuiz();
    if (currentQuiz == null) return;
    final questionRepo = ref.read(questionRepositoryProvider);
    final loadedQuestions = currentQuiz.questionIds.map((id) => questionRepo.getById(id)!).toList();
    state = QuizState(
      currentQuiz: currentQuiz,
      questions: loadedQuestions,
      remainingSeconds: currentQuiz.remainingSeconds,
      isFinished: currentQuiz.remainingSeconds <= 0 || currentQuiz.currentIndex >= currentQuiz.questionIds.length,
    );
  }

  Question? get currentQuestion {
    final currentQuiz = state.currentQuiz;
    if (currentQuiz == null) return null;
    if (currentQuiz.currentIndex >= state.questions.length) return null;
    return state.questions[currentQuiz.currentIndex];
  }

  List<Answer> get currentAnswers {
    final q = currentQuestion;
    if (q == null) return [];
    return ref.read(answerRepositoryProvider).getAllForQuestion(q.id);
  }

  /// Select an answer for the current question. Advances to next question automatically.
  Future<void> selectAnswer(String answerId) async {
    final sessionRepo = QuizSessionRepository();
    final currentQuiz = state.currentQuiz;
    if (currentQuiz == null) return;
    final questionId = currentQuiz.questionIds[currentQuiz.currentIndex];
    await sessionRepo.updateAnswer(questionId, answerId);
    // Move to next question
    await sessionRepo.advance();
    final updatedQuiz = sessionRepo.getCurrentQuiz()!;
    // update state
    state = QuizState(
      currentQuiz: updatedQuiz,
      questions: state.questions,
      remainingSeconds: updatedQuiz.remainingSeconds,
      isFinished: updatedQuiz.currentIndex >= updatedQuiz.questionIds.length || updatedQuiz.remainingSeconds <= 0,
    );
  }

  /// Timer tick updates remaining seconds and checks for finish.
  void _tick() {
    final currentQuiz = state.currentQuiz;
    if (currentQuiz == null) return;
    final remaining = currentQuiz.remainingSeconds;
    final finished = remaining <= 0 || currentQuiz.currentIndex >= currentQuiz.questionIds.length;
    state = QuizState(
      currentQuiz: currentQuiz,
      questions: state.questions,
      remainingSeconds: remaining,
      isFinished: finished,
    );
    if (!finished) {
      // Trigger warning haptic at 2 minute mark
      if (remaining == 120) {
        // call a heavy impact for warning
        HapticFeedback.heavyImpact();
      }
    } else {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Provider for the quiz controller.
final quizControllerProvider = StateNotifierProvider<QuizController, QuizState>((ref) {
  return QuizController(ref);
});