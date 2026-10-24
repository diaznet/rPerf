// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'performance_point.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PerformancePointAdapter extends TypeAdapter<PerformancePoint> {
  @override
  final typeId = 1;

  @override
  PerformancePoint read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PerformancePoint(
      runwayType: fields[0] as String,
      weightKg: (fields[1] as num).toDouble(),
      pressureAltitudeFt: (fields[2] as num).toDouble(),
      deltaIsaC: (fields[3] as num).toDouble(),
      takeoffGroundRollM: (fields[4] as num).toDouble(),
      takeoffOver50M: (fields[5] as num).toDouble(),
      landingGroundRollM: (fields[6] as num).toDouble(),
      landingOver50M: (fields[7] as num).toDouble(),
      headwindTakeoffPercentPerKt: (fields[8] as num?)?.toDouble(),
      tailwindTakeoffPercentPerKt: (fields[9] as num?)?.toDouble(),
      headwindLandingPercentPerKt: (fields[10] as num?)?.toDouble(),
      tailwindLandingPercentPerKt: (fields[11] as num?)?.toDouble(),
      slopeTakeoffPercentPerPercent: (fields[12] as num?)?.toDouble(),
      slopeLandingPercentPerPercent: (fields[13] as num?)?.toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, PerformancePoint obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.runwayType)
      ..writeByte(1)
      ..write(obj.weightKg)
      ..writeByte(2)
      ..write(obj.pressureAltitudeFt)
      ..writeByte(3)
      ..write(obj.deltaIsaC)
      ..writeByte(4)
      ..write(obj.takeoffGroundRollM)
      ..writeByte(5)
      ..write(obj.takeoffOver50M)
      ..writeByte(6)
      ..write(obj.landingGroundRollM)
      ..writeByte(7)
      ..write(obj.landingOver50M)
      ..writeByte(8)
      ..write(obj.headwindTakeoffPercentPerKt)
      ..writeByte(9)
      ..write(obj.tailwindTakeoffPercentPerKt)
      ..writeByte(10)
      ..write(obj.headwindLandingPercentPerKt)
      ..writeByte(11)
      ..write(obj.tailwindLandingPercentPerKt)
      ..writeByte(12)
      ..write(obj.slopeTakeoffPercentPerPercent)
      ..writeByte(13)
      ..write(obj.slopeLandingPercentPerPercent);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PerformancePointAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
