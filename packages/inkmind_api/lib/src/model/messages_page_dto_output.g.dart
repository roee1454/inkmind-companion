// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'messages_page_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessagesPageDtoOutput _$MessagesPageDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MessagesPageDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['messages', 'hasMore']);
  final val = MessagesPageDtoOutput(
    messages: $checkedConvert(
      'messages',
      (v) => (v as List<dynamic>)
          .map(
            (e) => MessagesPageDtoOutputMessagesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    hasMore: $checkedConvert('hasMore', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$MessagesPageDtoOutputToJson(
  MessagesPageDtoOutput instance,
) => <String, dynamic>{
  'messages': instance.messages.map((e) => e.toJson()).toList(),
  'hasMore': instance.hasMore,
};
