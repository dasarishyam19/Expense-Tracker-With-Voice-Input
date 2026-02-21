// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_expense.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ParticipantAdapter extends TypeAdapter<Participant> {
  @override
  final int typeId = 4;

  @override
  Participant read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Participant(
      id: fields[0] as String,
      name: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Participant obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParticipantAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GroupExpenseAdapter extends TypeAdapter<GroupExpense> {
  @override
  final int typeId = 5;

  @override
  GroupExpense read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GroupExpense(
      id: fields[0] as String,
      description: fields[1] as String,
      amount: fields[2] as double,
      payerId: fields[3] as String,
      date: fields[4] as DateTime,
      splits: (fields[5] as Map).cast<String, double>(),
      isSettled: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, GroupExpense obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.payerId)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.splits)
      ..writeByte(6)
      ..write(obj.isSettled);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GroupExpenseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
