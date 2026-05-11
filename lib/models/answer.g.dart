// GENERATED CODE - HAND WRITTEN ADAPTERS FOR OFFLINE USE

import 'package:hive/hive.dart';
import 'answer.dart';

class AnswerAdapter extends TypeAdapter<Answer> {
  @override
  final int typeId = 2;

  @override
  Answer read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final Map<int, dynamic> fields = {};
    for (int i = 0; i < numOfFields; i++) {
      final field = reader.readByte();
      fields[field] = reader.read();
    }
    return Answer(
      id: fields[0] as String,
      questionId: fields[1] as String,
      text: fields[2] as String,
      isCorrect: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Answer obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.questionId)
      ..writeByte(2)
      ..write(obj.text)
      ..writeByte(3)
      ..write(obj.isCorrect);
  }
}