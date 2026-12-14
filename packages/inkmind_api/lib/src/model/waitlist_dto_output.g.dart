// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistDtoOutput _$WaitlistDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('WaitlistDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['entries']);
      final val = WaitlistDtoOutput(
        entries: $checkedConvert(
          'entries',
          (v) => (v as List<dynamic>)
              .map(
                (e) => WaitlistDtoOutputEntriesInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$WaitlistDtoOutputToJson(WaitlistDtoOutput instance) =>
    <String, dynamic>{
      'entries': instance.entries.map((e) => e.toJson()).toList(),
    };
