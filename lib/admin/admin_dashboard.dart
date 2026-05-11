import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hive_service.dart';
import '../models/question.dart';
import '../models/answer.dart';
import 'providers.dart';

/// Main dashboard for managing questions and answers. Optimised for large
/// tablet screens with a split view layout.
class AdminDashboard extends ConsumerStatefulWidget {
  const AdminDashboard({super.key});

  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  final TextEditingController _questionTextController = TextEditingController();
  String? _imagePath;
  QuestionCategory _category = QuestionCategory.roadRules;
  int _difficulty = 3;

  @override
  void initState() {
    super.initState();
    // ensure hive is initialised
    HiveService.init();
  }

  void _selectQuestion(Question question) {
    ref.read(selectedQuestionIdProvider.notifier).state = question.id;
    _questionTextController.text = question.text;
    _imagePath = question.imagePath;
    _category = question.category;
    _difficulty = question.difficulty;
  }

  @override
  Widget build(BuildContext context) {
    final questions = ref.watch(questionsProvider);
    final selectedId = ref.watch(selectedQuestionIdProvider);
    final answers = ref.watch(answersForSelectedQuestionProvider);
    final settingsRepo = ref.read(settingsRepositoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
      ),
      body: Row(
        children: [
          // Left pane: list of questions
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Questions',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          // create a new blank question with placeholder text and answers
                          final newQuestionId = await ref.read(questionRepositoryProvider).add(
                                text: 'New Question',
                                category: QuestionCategory.roadRules,
                                difficulty: 1,
                                correctAnswerId: '',
                                imagePath: null,
                              );
                          // create two answers as placeholders
                          await ref.read(answerRepositoryProvider).add(
                            questionId: newQuestionId,
                            text: 'Answer 1',
                            isCorrect: true,
                          );
                          await ref.read(answerRepositoryProvider).add(
                            questionId: newQuestionId,
                            text: 'Answer 2',
                            isCorrect: false,
                          );
                          // refresh list
                          ref.refresh(questionsProvider);
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      final q = questions[index];
                      return ListTile(
                        title: Text(q.text),
                        subtitle: Text('${q.category.name} • Difficulty ${q.difficulty}'),
                        selected: q.id == selectedId,
                        onTap: () => _selectQuestion(q),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            ref.read(questionsProvider.notifier).deleteQuestion(q.id);
                            if (selectedId == q.id) {
                              ref.read(selectedQuestionIdProvider.notifier).state = null;
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Right pane: editing form
          Expanded(
            flex: 3,
            child: selectedId == null
                ? const Center(child: Text('Select a question to edit'))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _questionTextController,
                          decoration: const InputDecoration(labelText: 'Question Text'),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<QuestionCategory>(
                          value: _category,
                          decoration: const InputDecoration(labelText: 'Category'),
                          items: QuestionCategory.values
                              .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) setState(() => _category = value);
                          },
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Slider(
                                label: 'Difficulty $_difficulty',
                                value: _difficulty.toDouble(),
                                min: 1,
                                max: 5,
                                divisions: 4,
                                onChanged: (v) {
                                  setState(() => _difficulty = v.round());
                                },
                              ),
                            ),
                            Text('$_difficulty'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // global difficulty toggle for student side
                        Row(
                          children: [
                            const Text('Global Difficulty: '),
                            Expanded(
                              child: Slider(
                                value: settingsRepo.globalDifficulty.toDouble(),
                                min: 1,
                                max: 5,
                                divisions: 4,
                                onChanged: (value) {
                                  setState(() {
                                    settingsRepo.globalDifficulty = value.round();
                                  });
                                },
                              ),
                            ),
                            Text('${settingsRepo.globalDifficulty}'),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('Answers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: answers.length,
                          itemBuilder: (context, index) {
                            final answer = answers[index];
                            return Card(
                              child: ListTile(
                                title: Text(answer.text),
                                leading: Checkbox(
                                  value: answer.isCorrect,
                                  onChanged: (value) async {
                                    // ensure only one answer is correct
                                    final repo = ref.read(answerRepositoryProvider);
                                    // update current answer
                                    await repo.update(answer.copyWith(isCorrect: value ?? false));
                                    // set others to false if this one is true
                                    if (value == true) {
                                      for (final other in answers) {
                                        if (other.id != answer.id && other.isCorrect) {
                                          await repo.update(other.copyWith(isCorrect: false));
                                        }
                                      }
                                    }
                                    setState(() {});
                                  },
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () async {
                                    await ref.read(answerRepositoryProvider).delete(answer.id);
                                    setState(() {});
                                  },
                                ),
                                onTap: () async {
                                  // edit answer text via dialog
                                  final controller = TextEditingController(text: answer.text);
                                  final result = await showDialog<String?>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Edit Answer'),
                                      content: TextField(controller: controller),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context, null),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(context, controller.text),
                                          child: const Text('Save'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (result != null && result.isNotEmpty) {
                                    await ref.read(answerRepositoryProvider).update(answer.copyWith(text: result));
                                    setState(() {});
                                  }
                                },
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final repo = ref.read(answerRepositoryProvider);
                            await repo.add(
                              questionId: selectedId!,
                              text: 'New answer',
                              isCorrect: false,
                            );
                            setState(() {});
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Answer'),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () async {
                            // persist question updates
                            final repo = ref.read(questionRepositoryProvider);
                            final original = repo.getById(selectedId!);
                            if (original != null) {
                              final updated = original.copyWith(
                                text: _questionTextController.text,
                                imagePath: _imagePath,
                                category: _category,
                                difficulty: _difficulty,
                              );
                              await repo.update(updated);
                              await ref.read(questionsProvider.notifier).updateQuestion(updated);
                            }
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Question saved')));
                          },
                          child: const Text('Save Question'),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}