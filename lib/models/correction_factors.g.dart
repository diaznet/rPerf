// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correction_factors.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CorrectionFactorsAdapter extends TypeAdapter<CorrectionFactors> {
  @override
  final typeId = 2;

  @override
  CorrectionFactors read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1, field2, field3, field4, field5;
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
        default:
          reader.read();
      }
    }
    return CorrectionFactors(
      headwindTakeoffPercentPerKt:
          field0 == null ? 0.0 : (field0 as num).toDouble(),
      tailwindTakeoffPercentPerKt:
          field1 == null ? 0.0 : (field1 as num).toDouble(),
      headwindLandingPercentPerKt:
          field2 == null ? 0.0 : (field2 as num).toDouble(),
      tailwindLandingPercentPerKt:
          field3 == null ? 0.0 : (field3 as num).toDouble(),
      slopeTakeoffPercentPerPercent:
          field4 == null ? 0.0 : (field4 as num).toDouble(),
      slopeLandingPercentPerPercent:
          field5 == null ? 0.0 : (field5 as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, CorrectionFactors obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.headwindTakeoffPercentPerKt)
      ..writeByte(1)
      ..write(obj.tailwindTakeoffPercentPerKt)
      ..writeByte(2)
      ..write(obj.headwindLandingPercentPerKt)
      ..writeByte(3)
      ..write(obj.tailwindLandingPercentPerKt)
      ..writeByte(4)
      ..write(obj.slopeTakeoffPercentPerPercent)
      ..writeByte(5)
      ..write(obj.slopeLandingPercentPerPercent);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CorrectionFactorsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
