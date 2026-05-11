// GENERATED CODE - HAND WRITTEN ADAPTERS FOR OFFLINE USE

import 'package:hive/hive.dart';
import 'question.dart';

class QuestionCategoryAdapter extends TypeAdapter<QuestionCategory> {
  @override
  final int typeId = 0;

  @override
  QuestionCategory read(BinaryReader reader) {
    final index = reader.readByte();
    return QuestionCategory.values[index];
  }

  @override
  void write(BinaryWriter writer, QuestionCategory obj) {
    writer.writeByte(obj.index);
  }
}

class QuestionAdapter extends TypeAdapter<Question> {
  @override
  final int typeId = 1;

  @override
  Question read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final Map<int, dynamic> fields = {};
    for (int i = 0; i < numOfFields; i++) {
      final field = reader.readByte();
      fields[field] = reader.read();
    }
    return Question(
      id: fields[0] as String,
      text: fields[1] as String,
      imagePath: fields[2] as String?,
      category: fields[3] as QuestionCategory,
      difficulty: fields[4] as int,
      correctAnswerId: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Question obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.imagePath)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.difficulty)
      ..writeByte(5)
      ..write(obj.correctAnswerId);
  }
}