//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'mcp_conversation_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class McpConversationDtoOutput {
  /// Returns a new [McpConversationDtoOutput] instance.
  McpConversationDtoOutput({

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
  unknownEnumValue: McpConversationDtoOutputChannelEnum.unknownDefaultOpenApi,
  )


  final McpConversationDtoOutputChannelEnum channel;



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
    bool operator ==(Object other) => identical(this, other) || other is McpConversationDtoOutput &&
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

  factory McpConversationDtoOutput.fromJson(Map<String, dynamic> json) => _$McpConversationDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$McpConversationDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum McpConversationDtoOutputChannelEnum {
@JsonValue(r'web')
web(r'web'),
@JsonValue(r'whatsapp')
whatsapp(r'whatsapp'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const McpConversationDtoOutputChannelEnum(this.value);

final String value;

@override
String toString() => value;
}


