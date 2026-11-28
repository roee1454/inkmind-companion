// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_project_result_dto_output_active.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveProjectResultDtoOutputActive _$ActiveProjectResultDtoOutputActiveFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ActiveProjectResultDtoOutputActive', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['project', 'otherOpen']);
  final val = ActiveProjectResultDtoOutputActive(
    project: $checkedConvert(
      'project',
      (v) => ActiveProjectResultDtoOutputActiveProject.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
    otherOpen: $checkedConvert('otherOpen', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ActiveProjectResultDtoOutputActiveToJson(
  ActiveProjectResultDtoOutputActive instance,
) => <String, dynamic>{
  'project': instance.project.toJson(),
  'otherOpen': instance.otherOpen,
};
