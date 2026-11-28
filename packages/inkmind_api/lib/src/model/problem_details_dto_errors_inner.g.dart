// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'problem_details_dto_errors_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProblemDetailsDtoErrorsInner _$ProblemDetailsDtoErrorsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProblemDetailsDtoErrorsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['path', 'message']);
  final val = ProblemDetailsDtoErrorsInner(
    path: $checkedConvert('path', (v) => v as String),
    message: $checkedConvert('message', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ProblemDetailsDtoErrorsInnerToJson(
  ProblemDetailsDtoErrorsInner instance,
) => <String, dynamic>{'path': instance.path, 'message': instance.message};
