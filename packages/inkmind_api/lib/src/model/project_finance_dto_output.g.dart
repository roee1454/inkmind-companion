// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_finance_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectFinanceDtoOutput _$ProjectFinanceDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectFinanceDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'projectId',
      'title',
      'appointments',
      'payments',
      'balance',
      'quoteMin',
      'quoteMax',
      'estimatedSessions',
      'depositApplication',
    ],
  );
  final val = ProjectFinanceDtoOutput(
    projectId: $checkedConvert('projectId', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    appointments: $checkedConvert(
      'appointments',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProjectFinanceDtoOutputAppointmentsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    payments: $checkedConvert(
      'payments',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProjectFinanceDtoOutputPaymentsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    balance: $checkedConvert(
      'balance',
      (v) => ProjectFinanceDtoOutputBalance.fromJson(v as Map<String, dynamic>),
    ),
    quoteMin: $checkedConvert('quoteMin', (v) => (v as num?)?.toInt()),
    quoteMax: $checkedConvert('quoteMax', (v) => (v as num?)?.toInt()),
    estimatedSessions: $checkedConvert(
      'estimatedSessions',
      (v) => (v as num?)?.toInt(),
    ),
    depositApplication: $checkedConvert(
      'depositApplication',
      (v) => $enumDecode(
        _$ProjectFinanceDtoOutputDepositApplicationEnumEnumMap,
        v,
        unknownValue:
            ProjectFinanceDtoOutputDepositApplicationEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProjectFinanceDtoOutputToJson(
  ProjectFinanceDtoOutput instance,
) => <String, dynamic>{
  'projectId': instance.projectId,
  'title': instance.title,
  'appointments': instance.appointments.map((e) => e.toJson()).toList(),
  'payments': instance.payments.map((e) => e.toJson()).toList(),
  'balance': instance.balance.toJson(),
  'quoteMin': instance.quoteMin,
  'quoteMax': instance.quoteMax,
  'estimatedSessions': instance.estimatedSessions,
  'depositApplication':
      _$ProjectFinanceDtoOutputDepositApplicationEnumEnumMap[instance
          .depositApplication]!,
};

const _$ProjectFinanceDtoOutputDepositApplicationEnumEnumMap = {
  ProjectFinanceDtoOutputDepositApplicationEnum.firstSession: 'first_session',
  ProjectFinanceDtoOutputDepositApplicationEnum.lastSession: 'last_session',
  ProjectFinanceDtoOutputDepositApplicationEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
