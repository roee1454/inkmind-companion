// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tick_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TickResultDtoOutput _$TickResultDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TickResultDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'consultationFollowups',
          'projectsLost',
          'staffDigest',
          'total',
        ],
      );
      final val = TickResultDtoOutput(
        consultationFollowups: $checkedConvert(
          'consultationFollowups',
          (v) => (v as num).toInt(),
        ),
        projectsLost: $checkedConvert(
          'projectsLost',
          (v) => (v as num).toInt(),
        ),
        staffDigest: $checkedConvert('staffDigest', (v) => (v as num).toInt()),
        total: $checkedConvert('total', (v) => (v as num).toInt()),
        plan: $checkedConvert(
          'plan',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => (e as Map<String, dynamic>).map(
                  (k, e) => MapEntry(k, e as Object),
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TickResultDtoOutputToJson(
  TickResultDtoOutput instance,
) => <String, dynamic>{
  'consultationFollowups': instance.consultationFollowups,
  'projectsLost': instance.projectsLost,
  'staffDigest': instance.staffDigest,
  'total': instance.total,
  'plan': ?instance.plan,
};
