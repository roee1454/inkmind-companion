//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'mcp_conversation_detail_dto_output_conversation.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class McpConversationDetailDtoOutputConversation {
  /// Returns a new [McpConversationDetailDtoOutputConversation] instance.
  McpConversationDetailDtoOutputConversation({

    required  this.id,

    required  this.title,

    required  this.channel,

    required  this.lastMessageAt,

    required  this.lastReadAt,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'channel',
    required: true,
    includeIfNull: false,
  unknownEnumValue: McpConversationDetailDtoOutputConversationChannelEnum.unknownDefaultOpenApi,
  )


  final McpConversationDetailDtoOutputConversationChannelEnum channel;



  @JsonKey(
    
    name: r'lastMessageAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? lastMessageAt;



  @JsonKey(
    
    name: r'lastReadAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? lastReadAt;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is McpConversationDetailDtoOutputConversation &&
      other.id == id &&
      other.title == title &&
      other.channel == channel &&
      other.lastMessageAt == lastMessageAt &&
      other.lastReadAt == lastReadAt &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        title.hashCode +
        channel.hashCode +
        (lastMessageAt == null ? 0 : lastMessageAt.hashCode) +
        (lastReadAt == null ? 0 : lastReadAt.hashCode) +
        createdAt.hashCode;

  factory McpConversationDetailDtoOutputConversation.fromJson(Map<String, dynamic> json) => _$McpConversationDetailDtoOutputConversationFromJson(json);

  Map<String, dynamic> toJson() => _$McpConversationDetailDtoOutputConversationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum McpConversationDetailDtoOutputConversationChannelEnum {
@JsonValue(r'web')
web(r'web'),
@JsonValue(r'whatsapp')
whatsapp(r'whatsapp'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const McpConversationDetailDtoOutputConversationChannelEnum(this.value);

final String value;

@override
String toString() => value;
}


