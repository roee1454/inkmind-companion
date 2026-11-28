// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_sync_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleSyncResultDtoOutput _$GoogleSyncResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GoogleSyncResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['ok', 'syncStatus']);
  final val = GoogleSyncResultDtoOutput(
    ok: $checkedConvert('ok', (v) => v as bool),
    syncStatus: $checkedConvert(
      'syncStatus',
      (v) => $enumDecodeNullable(
        _$GoogleSyncResultDtoOutputSyncStatusEnumEnumMap,
        v,
        unknownValue:
            GoogleSyncResultDtoOutputSyncStatusEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$GoogleSyncResultDtoOutputToJson(
  GoogleSyncResultDtoOutput instance,
) => <String, dynamic>{
  'ok': instance.ok,
  'syncStatus':
      _$GoogleSyncResultDtoOutputSyncStatusEnumEnumMap[instance.syncStatus],
};

const _$GoogleSyncResultDtoOutputSyncStatusEnumEnumMap = {
  GoogleSyncResultDtoOutputSyncStatusEnum.synced: 'synced',
  GoogleSyncResultDtoOutputSyncStatusEnum.pending: 'pending',
  GoogleSyncResultDtoOutputSyncStatusEnum.pushFailed: 'push_failed',
  GoogleSyncResultDtoOutputSyncStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
