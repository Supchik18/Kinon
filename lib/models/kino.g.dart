// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kino.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class KinoAdapter extends TypeAdapter<Kino> {
  @override
  final int typeId = 0;

  @override
  Kino read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Kino()
      ..name = fields[0] as String
      ..description = fields[1] as String
      ..year = fields[2] as int
      ..author = fields[3] as String;
  }

  @override
  void write(BinaryWriter writer, Kino obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.year)
      ..writeByte(3)
      ..write(obj.author);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KinoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
