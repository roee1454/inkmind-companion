// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_overview_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerOverviewDtoOutput _$CustomerOverviewDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerOverviewDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['conversationId', 'projects', 'payments', 'totals'],
  );
  final val = CustomerOverviewDtoOutput(
    conversationId: $checkedConvert('conversationId', (v) => v as String?),
    projects: $checkedConvert(
      'projects',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ActiveProjectResultDtoOutputActiveProject.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    payments: $checkedConvert(
      'payments',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CustomerOverviewDtoOutputPaymentsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    totals: $checkedConvert(
      'totals',
      (v) =>
          CustomerOverviewDtoOutputTotals.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerOverviewDtoOutputToJson(
  CustomerOverviewDtoOutput instance,
) => <String, dynamic>{
  'conversationId': instance.conversationId,
  'projects': instance.projects.map((e) => e.toJson()).toList(),
  'payments': instance.payments.map((e) => e.toJson()).toList(),
  'totals': instance.totals.toJson(),
};
