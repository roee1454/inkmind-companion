// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_dto_output_audio.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageDtoOutputAudio _$MessageDtoOutputAudioFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MessageDtoOutputAudio', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['durationMs', 'waveform']);
  final val = MessageDtoOutputAudio(
    durationMs: $checkedConvert('durationMs', (v) => (v as num).toInt()),
    waveform: $checkedConvert(
      'waveform',
      (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$MessageDtoOutputAudioToJson(
  MessageDtoOutputAudio instance,
) => <String, dynamic>{
  'durationMs': instance.durationMs,
  'waveform': instance.waveform,
};
