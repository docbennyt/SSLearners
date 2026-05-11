import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/answer.dart';
import '../data/answer_repository.dart';
import '../data/progress_repository.dart';
import '../models/question.dart';
import 'quiz_controller.dart';
import 'result_screen.dart';

/// Screen presenting questions one at a time with a timer. Navigation is locked: once an answer is selected
/// the controller advances to the next question and the user cannot go back. When the quiz finishes (either by
/// completion or timer expiry) the screen navigates to the result summary.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen>
    with WidgetsBindingObserver {
  late final ProviderSubscription<QuizState> _subscription;

  @override
  void initState() {
    super.initState();
    // Register to observe lifecycle changes so we can update quiz state when
    // the app is paused or resumed. This ensures that when the device sleeps
    // or the user background the app, the timer and question index are
    // correctly recalculated upon return.
    WidgetsBinding.instance.addObserver(this);
    // Listen for quiz completion to navigate to results
    _subscription = ref.listen<QuizState>(quizControllerProvider, (previous, next) {
      if (next.isFinished && previous?.isFinished == false) {
        // Delay navigation slightly to allow UI to rebuild
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const ResultScreen()),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription.close();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When the app resumes, recalculate remaining time and progress
    if (state == AppLifecycleState.resumed) {
      ref.read(quizControllerProvider.notifier).resume();
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizControllerProvider);
    final currentQuestion = ref.read(quizControllerProvider.notifier).currentQuestion;
    final answers = ref.read(quizControllerProvider.notifier).currentAnswers;
    if (quizState.currentQuiz == null || currentQuestion == null) {
      return const Scaffold(
        body: Center(child: Text('Loading...')),
      );
    }
    final remaining = quizState.remainingSeconds;
    final total = quizState.currentQuiz!.durationSeconds;
    final ratio = remaining / total;
    final timerColor = _getTimerColor(ratio);
    final progressText = 'Question ${quizState.currentQuiz!.currentIndex + 1} / ${quizState.currentQuiz!.questionIds.length}';
    return WillPopScope(
      onWillPop: () async => false, // disable back navigation
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quiz'),
          automaticallyImplyLeading: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(progressText, style: const TextStyle(fontSize: 16)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: timerColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _formatDuration(Duration(seconds: remaining)),
                      style: TextStyle(color: timerColor, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                  child: SingleChildScrollView(
                    key: ValueKey(currentQuestion.id),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentQuestion.text,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        if (currentQuestion.imagePath != null) ...[
                          const SizedBox(height: 16),
                          Image.asset(
                            currentQuestion.imagePath!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Image.asset('assets/images/placeholder.png'),
                          ),
                        ],
                        const SizedBox(height: 24),
                        for (final answer in answers) ...[
                          _AnswerOption(
                            answer: answer,
                            onSelected: () async {
                              if (answer.isCorrect) {
                                HapticFeedback.mediumImpact();
                              } else {
                                HapticFeedback.heavyImpact();
                              }
                              await ref.read(quizControllerProvider.notifier).selectAnswer(answer.id);
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Color _getTimerColor(double ratio) {
    if (ratio > 0.5) {
      return Colors.green;
    } else if (ratio > 0.2) {
      return Colors.amber;
    } else {
      return Colors.red;
    }
  }
}

/// Widget representing a single answer option. Ensures the touch target is at least 48dp high and wide【201018499871561†L473-L476】.
class _AnswerOption extends StatelessWidget {
  const _AnswerOption({required this.answer, required this.onSelected});
  final Answer answer;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onPressed: onSelected,
      child: Text(
        answer.text,
        style: const TextStyle(fontSize: 18),
      ),
    );
  }
}