// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tick_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TickResultDtoOutput _$TickResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TickResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'reminders3d',
      'reminders1d',
      'healingChecks',
      'stalledNudges',
      'projectFeedback',
      'consultationFollowups',
      'projectsLost',
      'pastCompleted',
      'stalePendingCancelled',
      'staffDigest',
      'reconciled',
      'total',
    ],
  );
  final val = TickResultDtoOutput(
    reminders3d: $checkedConvert('reminders3d', (v) => (v as num).toInt()),
    reminders1d: $checkedConvert('reminders1d', (v) => (v as num).toInt()),
    healingChecks: $checkedConvert('healingChecks', (v) => (v as num).toInt()),
    stalledNudges: $checkedConvert('stalledNudges', (v) => (v as num).toInt()),
    projectFeedback: $checkedConvert(
      'projectFeedback',
      (v) => (v as num).toInt(),
    ),
    consultationFollowups: $checkedConvert(
      'consultationFollowups',
      (v) => (v as num).toInt(),
    ),
    projectsLost: $checkedConvert('projectsLost', (v) => (v as num).toInt()),
    pastCompleted: $checkedConvert('pastCompleted', (v) => (v as num).toInt()),
    stalePendingCancelled: $checkedConvert(
      'stalePendingCancelled',
      (v) => (v as num).toInt(),
    ),
    staffDigest: $checkedConvert('staffDigest', (v) => (v as num).toInt()),
    reconciled: $checkedConvert('reconciled', (v) => (v as num).toInt()),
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
  'reminders3d': instance.reminders3d,
  'reminders1d': instance.reminders1d,
  'healingChecks': instance.healingChecks,
  'stalledNudges': instance.stalledNudges,
  'projectFeedback': instance.projectFeedback,
  'consultationFollowups': instance.consultationFollowups,
  'projectsLost': instance.projectsLost,
  'pastCompleted': instance.pastCompleted,
  'stalePendingCancelled': instance.stalePendingCancelled,
  'staffDigest': instance.staffDigest,
  'reconciled': instance.reconciled,
  'total': instance.total,
  'plan': ?instance.plan,
};
