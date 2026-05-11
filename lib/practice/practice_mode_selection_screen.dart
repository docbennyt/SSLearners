import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/quiz_session_repository.dart';
import '../data/question_repository.dart';
import '../data/progress_repository.dart';
import '../models/question.dart';
import '../models/current_quiz.dart';
import '../models/user_progress.dart';
import 'quiz_controller.dart';
import 'quiz_screen.dart';
import 'category_selection_screen.dart';

/// Screen allowing the learner to choose between VID simulation or topical practice.
class PracticeModeSelectionScreen extends ConsumerWidget {
  const PracticeModeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizSessionRepo = QuizSessionRepository();
    final existing = quizSessionRepo.getCurrentQuiz();
    return Scaffold(
      appBar: AppBar(title: const Text('Practice Mode')),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (existing != null)
              ElevatedButton(
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 56)),
                onPressed: () {
                  // Resume
                  ref.read(quizControllerProvider.notifier).resume();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const QuizScreen()),
                  );
                },
                child: const Text('Resume Quiz', style: TextStyle(fontSize: 20)),
              ),
            if (existing != null) const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 56)),
              onPressed: () async {
                // start simulation
                await ref.read(quizControllerProvider.notifier).startSimulation();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                );
              },
              child: const Text('VID Simulation Test', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 56)),
              onPressed: () {
                // go to category selection for practice
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CategorySelectionScreen()),
                );
              },
              child: const Text('Topical Practice', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}