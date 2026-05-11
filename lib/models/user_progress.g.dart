// GENERATED CODE - HAND WRITTEN ADAPTERS FOR OFFLINE USE

import 'package:hive/hive.dart';
import 'user_progress.dart';
import 'question.dart';

class UserProgressAdapter extends TypeAdapter<UserProgress> {
  @override
  final int typeId = 3;

  @override
  UserProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final Map<int, dynamic> fields = {};
    for (int i = 0; i < numOfFields; i++) {
      final field = reader.readByte();
      fields[field] = reader.read();
    }
    final progress = UserProgress(
      attempts: (fields[0] as Map?)?.cast<QuestionCategory, int>(),
      failures: (fields[1] as Map?)?.cast<QuestionCategory, int>(),
    );
    if (fields.containsKey(2)) {
      final qFail = (fields[2] as Map).cast<String, int>();
      progress.questionFailures.addAll(qFail);
    }
    return progress;
  }

  @override
  void write(BinaryWriter writer, UserProgress obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.attempts)
      ..writeByte(1)
      ..write(obj.failures)
      ..writeByte(2)
      ..write(obj.questionFailures);
  }
}