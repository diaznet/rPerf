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
    dynamic field0, field1, field2, field3, field4, field5, field6;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        case 3:
          field3 = reader.read();
        case 4:
          field4 = reader.read();
        case 5:
          field5 = reader.read();
        case 6:
          field6 = reader.read();
        default:
          reader.read();
      }
    }
    return Aircraft(
      id: field0 as String,
      registration: field1 as String,
      name: field2 as String,
      mtowKg: (field3 as num).toDouble(),
      correctionFactors: field5 as CorrectionFactors,
      grassPenaltyPercentIfNoGrassData: (field4 as num?)?.toDouble(),
      points: (field6 as List?)?.cast<PerformancePoint>(),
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
