import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/answer_repository.dart';
import '../data/question_repository.dart';
import '../admin/providers.dart';
import '../data/quiz_session_repository.dart';
import '../models/question.dart';
import '../models/current_quiz.dart';
import '../models/user_progress.dart';
import 'quiz_controller.dart';
import 'practice_mode_selection_screen.dart';
import 'package:flutter/services.dart';

/// Displays the result summary after a quiz. Shows pass/fail indicator, score, and breakdown by category.
class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  bool _vibrated = false;
  late int correctCount;
  late int total;
  late double scorePercent;
  late bool passed;
  late Map<QuestionCategory, Map<String, int>> breakdown;

  @override
  void initState() {
    super.initState();
    _computeResults();
    // trigger success or fail haptic once
    Future.microtask(() {
      if (!_vibrated) {
        _vibrated = true;
      if (passed) {
          // Use a medium impact vibration pattern for a positive result
          HapticFeedback.mediumImpact();
        } else {
          // Use a heavy impact vibration pattern for a negative result
          HapticFeedback.heavyImpact();
        }
      }
    });
  }

  void _computeResults() {
    final quizState = ref.read(quizControllerProvider);
    final currentQuiz = quizState.currentQuiz;
    if (currentQuiz == null) {
      correctCount = 0;
      total = 0;
      scorePercent = 0;
      passed = false;
      breakdown = {};
      return;
    }
    final questionRepo = ref.read(questionRepositoryProvider);
    final answerRepo = ref.read(answerRepositoryProvider);
    final progressRepo = ref.read(progressRepositoryProvider);
    int cCount = 0;
    final Map<QuestionCategory, Map<String, int>> tempBreakdown = {};
    for (final qId in currentQuiz.questionIds) {
      final question = questionRepo.getById(qId)!;
      final selectedAnswerId = currentQuiz.answers[qId];
      final answers = answerRepo.getAllForQuestion(qId);
      final selectedAnswer = answers.firstWhere((a) => a.id == selectedAnswerId, orElse: () => Answer(id: '', questionId: qId, text: '', isCorrect: false));
      final isCorrect = selectedAnswer.isCorrect;
      if (isCorrect) cCount++;
      progressRepo.recordResult(question, isCorrect);
      final cat = question.category;
      tempBreakdown.putIfAbsent(cat, () => {'correct': 0, 'wrong': 0});
      if (isCorrect) {
        tempBreakdown[cat]!['correct'] = tempBreakdown[cat]!['correct']! + 1;
      } else {
        tempBreakdown[cat]!['wrong'] = tempBreakdown[cat]!['wrong']! + 1;
      }
    }
    // Clear the current quiz session
    QuizSessionRepository().clear();
    correctCount = cCount;
    total = currentQuiz.questionIds.length;
    scorePercent = total > 0 ? (correctCount / total) * 100 : 0;
    passed = scorePercent >= 80;
    breakdown = tempBreakdown;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TweenAnimationBuilder<double>(
              tween: passed ? Tween(begin: 0.2, end: 0.4) : Tween(begin: 0.2, end: 0.2),
              duration: const Duration(seconds: 2),
              curve: Curves.easeInOut,
              builder: (context, value, child) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: passed
                        ? Colors.green.withOpacity(value)
                        : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        passed ? Icons.check_circle : Icons.highlight_off,
                        color: passed ? Colors.green : Colors.red,
                        size: 64,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        passed ? 'Pass' : 'Fail',
                        style: TextStyle(
                          color: passed ? Colors.green : Colors.red,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Score: $correctCount / $total (${scorePercent.toStringAsFixed(1)}%)',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            const Text('Performance by Category', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            for (final entry in breakdown.entries) ...[
              ListTile(
                title: Text(entry.key.name),
                subtitle: Text('Correct: ${entry.value['correct']}  •  Wrong: ${entry.value['wrong']}'),
              ),
              const Divider(),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 56)),
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const PracticeModeSelectionScreen()),
                  (route) => route.isFirst,
                );
              },
              child: const Text('Back to Practice Home', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}