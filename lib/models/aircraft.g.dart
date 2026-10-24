// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'aircraft.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AircraftAdapter extends TypeAdapter<Aircraft> {
  @override
  final typeId = 0;

  @override
  Aircraft read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Aircraft(
      id: fields[0] as String,
      registration: fields[1] as String,
      name: fields[2] as String,
      mtowKg: (fields[3] as num).toDouble(),
      correctionFactors: fields[5] as CorrectionFactors,
      grassPenaltyPercentIfNoGrassData: (fields[4] as num?)?.toDouble(),
      points: (fields[6] as List?)?.cast<PerformancePoint>(),
    );
  }

  @override
  void write(BinaryWriter writer, Aircraft obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.registration)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.mtowKg)
      ..writeByte(4)
      ..write(obj.grassPenaltyPercentIfNoGrassData)
      ..writeByte(5)
      ..write(obj.correctionFactors)
      ..writeByte(6)
      ..write(obj.points);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AircraftAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
