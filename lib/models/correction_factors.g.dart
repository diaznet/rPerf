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
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CorrectionFactors(
      headwindTakeoffPercentPerKt:
          fields[0] == null ? 0.0 : (fields[0] as num).toDouble(),
      tailwindTakeoffPercentPerKt:
          fields[1] == null ? 0.0 : (fields[1] as num).toDouble(),
      headwindLandingPercentPerKt:
          fields[2] == null ? 0.0 : (fields[2] as num).toDouble(),
      tailwindLandingPercentPerKt:
          fields[3] == null ? 0.0 : (fields[3] as num).toDouble(),
      slopeTakeoffPercentPerPercent:
          fields[4] == null ? 0.0 : (fields[4] as num).toDouble(),
      slopeLandingPercentPerPercent:
          fields[5] == null ? 0.0 : (fields[5] as num).toDouble(),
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
