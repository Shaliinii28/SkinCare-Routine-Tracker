// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skin_log.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SkinLogAdapter extends TypeAdapter<SkinLog> {
  @override
  final int typeId = 3;

  @override
  SkinLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SkinLog(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      photoPaths: (fields[2] as List?)?.cast<String>(),
      mood: fields[3] as String,
      conditions: (fields[4] as List).cast<String>(),
      rating: fields[5] as int?,
      notes: fields[6] as String,
      season: fields[7] as String?,
      lifestyleFactors: (fields[8] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, SkinLog obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.photoPaths)
      ..writeByte(3)
      ..write(obj.mood)
      ..writeByte(4)
      ..write(obj.conditions)
      ..writeByte(5)
      ..write(obj.rating)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.season)
      ..writeByte(8)
      ..write(obj.lifestyleFactors);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkinLogAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
