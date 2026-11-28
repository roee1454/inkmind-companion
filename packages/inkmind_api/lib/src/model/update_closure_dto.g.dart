// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_closure_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateClosureDto _$UpdateClosureDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateClosureDto', json, ($checkedConvert) {
      final val = UpdateClosureDto(
        date: $checkedConvert('date', (v) => v as String?),
        reason: $checkedConvert('reason', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$UpdateClosureDtoToJson(UpdateClosureDto instance) =>
    <String, dynamic>{'date': ?instance.date, 'reason': ?instance.reason};
