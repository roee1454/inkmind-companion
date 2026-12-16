// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_details_dto_output_files.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDetailsDtoOutputFiles _$ProjectDetailsDtoOutputFilesFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectDetailsDtoOutputFiles', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['inspiration', 'receipts']);
  final val = ProjectDetailsDtoOutputFiles(
    inspiration: $checkedConvert(
      'inspiration',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProjectDetailsDtoOutputFilesInspirationInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    receipts: $checkedConvert(
      'receipts',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProjectDetailsDtoOutputFilesInspirationInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProjectDetailsDtoOutputFilesToJson(
  ProjectDetailsDtoOutputFiles instance,
) => <String, dynamic>{
  'inspiration': instance.inspiration.map((e) => e.toJson()).toList(),
  'receipts': instance.receipts.map((e) => e.toJson()).toList(),
};
