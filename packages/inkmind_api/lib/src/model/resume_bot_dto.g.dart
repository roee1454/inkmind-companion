// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resume_bot_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResumeBotDto _$ResumeBotDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ResumeBotDto', json, ($checkedConvert) {
      final val = ResumeBotDto(
        triggerTurn: $checkedConvert('triggerTurn', (v) => v as bool?),
      );
      return val;
    });

Map<String, dynamic> _$ResumeBotDtoToJson(ResumeBotDto instance) =>
    <String, dynamic>{'triggerTurn': ?instance.triggerTurn};
