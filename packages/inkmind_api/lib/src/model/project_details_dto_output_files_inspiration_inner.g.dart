// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_details_dto_output_files_inspiration_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDetailsDtoOutputFilesInspirationInner
_$ProjectDetailsDtoOutputFilesInspirationInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectDetailsDtoOutputFilesInspirationInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'url',
      'downloadUrl',
      'name',
      'mime',
      'width',
      'height',
      'receivedAt',
      'payment',
    ],
  );
  final val = ProjectDetailsDtoOutputFilesInspirationInner(
    url: $checkedConvert('url', (v) => v as String),
    downloadUrl: $checkedConvert('downloadUrl', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    mime: $checkedConvert('mime', (v) => v as String?),
    width: $checkedConvert('width', (v) => (v as num?)?.toInt()),
    height: $checkedConvert('height', (v) => (v as num?)?.toInt()),
    receivedAt: $checkedConvert(
      'receivedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    payment: $checkedConvert(
      'payment',
      (v) => v == null
          ? null
          : ProjectDetailsDtoOutputFilesInspirationInnerPayment.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProjectDetailsDtoOutputFilesInspirationInnerToJson(
  ProjectDetailsDtoOutputFilesInspirationInner instance,
) => <String, dynamic>{
  'url': instance.url,
  'downloadUrl': instance.downloadUrl,
  'name': instance.name,
  'mime': instance.mime,
  'width': instance.width,
  'height': instance.height,
  'receivedAt': instance.receivedAt?.toIso8601String(),
  'payment': instance.payment?.toJson(),
};
