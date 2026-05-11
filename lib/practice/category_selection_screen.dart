import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/question.dart';
import '../data/question_repository.dart';
import '../admin/providers.dart';
import 'quiz_controller.dart';
import 'quiz_screen.dart';

/// Allows users to choose categories for topical practice. After selecting categories
/// and pressing Start, a practice quiz is generated prioritising weak areas.
class CategorySelectionScreen extends ConsumerStatefulWidget {
  const CategorySelectionScreen({super.key});

  @override
  ConsumerState<CategorySelectionScreen> createState() => _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends ConsumerState<CategorySelectionScreen> {
  final Map<QuestionCategory, bool> _selected = {
    for (final c in QuestionCategory.values) c: false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Categories')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose one or more categories to practise:', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  for (final category in QuestionCategory.values) ...[
                    CheckboxListTile(
                      value: _selected[category],
                      onChanged: (value) {
                        setState(() {
                          _selected[category] = value ?? false;
                        });
                      },
                      title: Text(category.name),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    ),
                  ],
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 56)),
              onPressed: () async {
                final selectedCategories = _selected.entries.where((e) => e.value).map((e) => e.key).toSet();
                final questionRepo = ref.read(questionRepositoryProvider);
                List<Question> filtered;
                if (selectedCategories.isEmpty) {
                  filtered = questionRepo.getAll();
                } else {
                  filtered = questionRepo.getAll().where((q) => selectedCategories.contains(q.category)).toList();
                }
                final progress = ref.read(progressRepositoryProvider).progress;
                final questionFailures = progress.questionFailures;
                await ref.read(quizControllerProvider.notifier).startPractice(
                  filteredQuestions: filtered,
                  questionFailures: questionFailures,
                );
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                );
              },
              child: const Text('Start Practice', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}