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
      'status',
      'place',
      'artistName',
      'wantedStart',
      'window',
      'currentAppointmentStart',
      'offeredStart',
      'joinedAt',
    ],
  );
  final val = WaitlistDtoOutputEntriesInner(
    id: $checkedConvert('id', (v) => v as String),
    customerId: $checkedConvert('customerId', (v) => v as String),
    customerName: $checkedConvert('customerName', (v) => v as String?),
    customerPhone: $checkedConvert('customerPhone', (v) => v as String?),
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
    currentAppointmentStart: $checkedConvert(
      'currentAppointmentStart',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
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
  'status': _$WaitlistDtoOutputEntriesInnerStatusEnumEnumMap[instance.status]!,
  'place': instance.place,
  'artistName': instance.artistName,
  'wantedStart': instance.wantedStart?.toIso8601String(),
  'window': instance.window?.toJson(),
  'currentAppointmentStart': instance.currentAppointmentStart
      ?.toIso8601String(),
  'offeredStart': instance.offeredStart?.toIso8601String(),
  'joinedAt': instance.joinedAt.toIso8601String(),
};

const _$WaitlistDtoOutputEntriesInnerStatusEnumEnumMap = {
  WaitlistDtoOutputEntriesInnerStatusEnum.watching: 'watching',
  WaitlistDtoOutputEntriesInnerStatusEnum.offered: 'offered',
  WaitlistDtoOutputEntriesInnerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
