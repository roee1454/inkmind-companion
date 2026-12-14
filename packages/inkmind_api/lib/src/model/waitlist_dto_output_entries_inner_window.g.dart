// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_dto_output_entries_inner_window.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistDtoOutputEntriesInnerWindow
_$WaitlistDtoOutputEntriesInnerWindowFromJson(Map<String, dynamic> json) =>
    $checkedCreate('WaitlistDtoOutputEntriesInnerWindow', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['days', 'from', 'to']);
      final val = WaitlistDtoOutputEntriesInnerWindow(
        days: $checkedConvert(
          'days',
          (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
        ),
        from: $checkedConvert('from', (v) => v as String),
        to: $checkedConvert('to', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$WaitlistDtoOutputEntriesInnerWindowToJson(
  WaitlistDtoOutputEntriesInnerWindow instance,
) => <String, dynamic>{
  'days': instance.days,
  'from': instance.from,
  'to': instance.to,
};
