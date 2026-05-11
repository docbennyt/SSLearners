import '../models/user_progress.dart';
import 'hive_service.dart';

class ProgressRepository {
  /// Returns the single [UserProgress] instance for the current user. If not present, create one.
  UserProgress get progress {
    if (HiveService.progressBox.isEmpty) {
      final progress = UserProgress();
      HiveService.progressBox.put('progress', progress);
      return progress;
    }
    return HiveService.progressBox.get('progress')!;
  }

  void recordResult(question, bool correct) {
    final prog = progress;
    prog.recordResult(question, correct);
  }
}