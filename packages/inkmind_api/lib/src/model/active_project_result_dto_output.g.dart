// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_project_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveProjectResultDtoOutput _$ActiveProjectResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ActiveProjectResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['active']);
  final val = ActiveProjectResultDtoOutput(
    active: $checkedConvert(
      'active',
      (v) => v == null
          ? null
          : ActiveProjectResultDtoOutputActive.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ActiveProjectResultDtoOutputToJson(
  ActiveProjectResultDtoOutput instance,
) => <String, dynamic>{'active': instance.active?.toJson()};
