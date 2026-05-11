import 'package:flutter/material.dart';

import '../data/question_repository.dart';

/// Utility class to preload image assets into the image cache. This reduces
/// perceived latency when images are first shown in the quiz.
class PreloadService {
  final QuestionRepository _questionRepository;
  PreloadService(this._questionRepository);

  Future<void> preloadAssets(BuildContext context) async {
    final questions = _questionRepository.getAll();
    for (final question in questions) {
      final imagePath = question.imagePath;
      if (imagePath != null && imagePath.isNotEmpty) {
        try {
          await precacheImage(AssetImage(imagePath), context);
        } catch (_) {
          // ignore errors, placeholders will be used at runtime
        }
      }
    }
  }
}