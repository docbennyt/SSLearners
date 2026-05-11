// GENERATED CODE - HAND WRITTEN ADAPTERS FOR OFFLINE USE

import 'package:hive/hive.dart';
import 'current_quiz.dart';

class QuizTypeAdapter extends TypeAdapter<QuizType> {
  @override
  final int typeId = 4;

  @override
  QuizType read(BinaryReader reader) {
    final index = reader.readByte();
    return QuizType.values[index];
  }

  @override
  void write(BinaryWriter writer, QuizType obj) {
    writer.writeByte(obj.index);
  }
}

class CurrentQuizAdapter extends TypeAdapter<CurrentQuiz> {
  @override
  final int typeId = 5;

  @override
  CurrentQuiz read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final Map<int, dynamic> fields = {};
    for (int i = 0; i < numOfFields; i++) {
      final field = reader.readByte();
      fields[field] = reader.read();
    }
    return CurrentQuiz(
      questionIds: (fields[0] as List).cast<String>(),
      answers: (fields[1] as Map).cast<String, String>(),
      currentIndex: fields[2] as int,
      startTime: fields[3] as DateTime,
      durationSeconds: fields[4] as int,
      type: fields[5] as QuizType,
    );
  }

  @override
  void write(BinaryWriter writer, CurrentQuiz obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.questionIds)
      ..writeByte(1)
      ..write(obj.answers)
      ..writeByte(2)
      ..write(obj.currentIndex)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.durationSeconds)
      ..writeByte(5)
      ..write(obj.type);
  }
}