// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_links_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SourceLinksDtoOutput _$SourceLinksDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SourceLinksDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['phone', 'links']);
  final val = SourceLinksDtoOutput(
    phone: $checkedConvert('phone', (v) => v as String?),
    links: $checkedConvert(
      'links',
      (v) => (v as List<dynamic>)
          .map(
            (e) => SourceLinksDtoOutputLinksInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SourceLinksDtoOutputToJson(
  SourceLinksDtoOutput instance,
) => <String, dynamic>{
  'phone': instance.phone,
  'links': instance.links.map((e) => e.toJson()).toList(),
};
