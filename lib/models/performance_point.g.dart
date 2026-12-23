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
    dynamic field0,
        field1,
        field2,
        field4,
        field5,
        field6,
        field7,
        field8,
        field9,
        field10,
        field11,
        field12,
        field13,
        field14;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        case 4:
          field4 = reader.read();
        case 5:
          field5 = reader.read();
        case 6:
          field6 = reader.read();
        case 7:
          field7 = reader.read();
        case 8:
          field8 = reader.read();
        case 9:
          field9 = reader.read();
        case 10:
          field10 = reader.read();
        case 11:
          field11 = reader.read();
        case 12:
          field12 = reader.read();
        case 13:
          field13 = reader.read();
        case 14:
          field14 = reader.read();
        default:
          reader.read();
      }
    }
    return PerformancePoint(
      runwayType: field0 as String,
      weightKg: (field1 as num).toDouble(),
      pressureAltitudeFt: (field2 as num).toDouble(),
      oatC: (field14 as num).toDouble(),
      takeoffGroundRollM: (field4 as num?)?.toDouble(),
      takeoffOver50M: (field5 as num?)?.toDouble(),
      landingGroundRollM: (field6 as num?)?.toDouble(),
      landingOver50M: (field7 as num?)?.toDouble(),
      headwindTakeoffPercentPerKt: (field8 as num?)?.toDouble(),
      tailwindTakeoffPercentPerKt: (field9 as num?)?.toDouble(),
      headwindLandingPercentPerKt: (field10 as num?)?.toDouble(),
      tailwindLandingPercentPerKt: (field11 as num?)?.toDouble(),
      slopeTakeoffPercentPerPercent: (field12 as num?)?.toDouble(),
      slopeLandingPercentPerPercent: (field13 as num?)?.toDouble(),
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
      ..write(obj.slopeLandingPercentPerPercent)
      ..writeByte(14)
      ..write(obj.oatC);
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
