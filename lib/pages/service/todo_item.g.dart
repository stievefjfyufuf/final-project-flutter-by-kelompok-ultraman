// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todo_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TodoItemAdapter extends TypeAdapter<TodoItem> {
  @override
  final int typeId = 0;

  @override
  TodoItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TodoItem(
      fields[0] as String,
      fields[1] as String,
      fields[2] as String,
      fields[4] as bool,
      (fields[3] as List).cast<String>(),
      time: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TodoItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.subtitle)
      ..writeByte(2)
      ..write(obj.notes)
      ..writeByte(3)
      ..write(obj.days)
      ..writeByte(4)
      ..write(obj.done)
      ..writeByte(5)
      ..write(obj.time);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LuckyBoxAdapter extends TypeAdapter<LuckyBox> {
  @override
  final int typeId = 1;

  @override
  LuckyBox read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LuckyBox(
      fields[0] as int,
      fields[1] as String,
      fields[2] as String,
      fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, LuckyBox obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.countspin)
      ..writeByte(1)
      ..write(obj.infolucky)
      ..writeByte(2)
      ..write(obj.reward)
      ..writeByte(3)
      ..write(obj.lastResetTime);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LuckyBoxAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
