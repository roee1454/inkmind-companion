// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_dto_output_entries_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistDtoOutputEntriesInner _$WaitlistDtoOutputEntriesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WaitlistDtoOutputEntriesInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'customerId',
      'customerName',
      'customerPhone',
      'conversationId',
      'status',
      'place',
      'artistId',
      'artistName',
      'wantedStart',
      'window',
      'currentAppointmentId',
      'currentAppointmentStart',
      'projectId',
      'projectTitle',
      'offeredStart',
      'joinedAt',
    ],
  );
  final val = WaitlistDtoOutputEntriesInner(
    id: $checkedConvert('id', (v) => v as String),
    customerId: $checkedConvert('customerId', (v) => v as String),
    customerName: $checkedConvert('customerName', (v) => v as String?),
    customerPhone: $checkedConvert('customerPhone', (v) => v as String?),
    conversationId: $checkedConvert('conversationId', (v) => v as String?),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$WaitlistDtoOutputEntriesInnerStatusEnumEnumMap,
        v,
        unknownValue:
            WaitlistDtoOutputEntriesInnerStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    place: $checkedConvert('place', (v) => (v as num).toInt()),
    artistId: $checkedConvert('artistId', (v) => v as String?),
    artistName: $checkedConvert('artistName', (v) => v as String?),
    wantedStart: $checkedConvert(
      'wantedStart',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    window: $checkedConvert(
      'window',
      (v) => v == null
          ? null
          : WaitlistDtoOutputEntriesInnerWindow.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    currentAppointmentId: $checkedConvert(
      'currentAppointmentId',
      (v) => v as String?,
    ),
    currentAppointmentStart: $checkedConvert(
      'currentAppointmentStart',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    projectId: $checkedConvert('projectId', (v) => v as String?),
    projectTitle: $checkedConvert('projectTitle', (v) => v as String?),
    offeredStart: $checkedConvert(
      'offeredStart',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    joinedAt: $checkedConvert('joinedAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$WaitlistDtoOutputEntriesInnerToJson(
  WaitlistDtoOutputEntriesInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'customerName': instance.customerName,
  'customerPhone': instance.customerPhone,
  'conversationId': instance.conversationId,
  'status': _$WaitlistDtoOutputEntriesInnerStatusEnumEnumMap[instance.status]!,
  'place': instance.place,
  'artistId': instance.artistId,
  'artistName': instance.artistName,
  'wantedStart': instance.wantedStart?.toIso8601String(),
  'window': instance.window?.toJson(),
  'currentAppointmentId': instance.currentAppointmentId,
  'currentAppointmentStart': instance.currentAppointmentStart
      ?.toIso8601String(),
  'projectId': instance.projectId,
  'projectTitle': instance.projectTitle,
  'offeredStart': instance.offeredStart?.toIso8601String(),
  'joinedAt': instance.joinedAt.toIso8601String(),
};

const _$WaitlistDtoOutputEntriesInnerStatusEnumEnumMap = {
  WaitlistDtoOutputEntriesInnerStatusEnum.watching: 'watching',
  WaitlistDtoOutputEntriesInnerStatusEnum.offered: 'offered',
  WaitlistDtoOutputEntriesInnerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
