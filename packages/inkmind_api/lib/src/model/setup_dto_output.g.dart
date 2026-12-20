// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'setup_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SetupDtoOutput _$SetupDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SetupDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['steps', 'stage', 'botReady', 'cardDismissed'],
      );
      final val = SetupDtoOutput(
        steps: $checkedConvert(
          'steps',
          (v) => (v as List<dynamic>)
              .map(
                (e) => SetupDtoOutputStepsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        stage: $checkedConvert('stage', (v) => (v as num?)?.toInt()),
        botReady: $checkedConvert('botReady', (v) => v as bool),
        cardDismissed: $checkedConvert('cardDismissed', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$SetupDtoOutputToJson(SetupDtoOutput instance) =>
    <String, dynamic>{
      'steps': instance.steps.map((e) => e.toJson()).toList(),
      'stage': instance.stage,
      'botReady': instance.botReady,
      'cardDismissed': instance.cardDismissed,
    };
