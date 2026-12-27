//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'message_dto_output_quoted.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessageDtoOutputQuoted {
  /// Returns a new [MessageDtoOutputQuoted] instance.
  MessageDtoOutputQuoted({

    required  this.id,

    required  this.senderType,

    required  this.senderStaffName,

    required  this.type,

    required  this.body,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'senderType',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MessageDtoOutputQuotedSenderTypeEnum.unknownDefaultOpenApi,
  )


  final MessageDtoOutputQuotedSenderTypeEnum senderType;



  @JsonKey(
    
    name: r'senderStaffName',
    required: true,
    includeIfNull: true,
  )


  final String? senderStaffName;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MessageDtoOutputQuotedTypeEnum.unknownDefaultOpenApi,
  )


  final MessageDtoOutputQuotedTypeEnum type;



  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessageDtoOutputQuoted &&
      other.id == id &&
      other.senderType == senderType &&
      other.senderStaffName == senderStaffName &&
      other.type == type &&
      other.body == body;

    @override
    int get hashCode =>
        id.hashCode +
        senderType.hashCode +
        (senderStaffName == null ? 0 : senderStaffName.hashCode) +
        type.hashCode +
        body.hashCode;

  factory MessageDtoOutputQuoted.fromJson(Map<String, dynamic> json) => _$MessageDtoOutputQuotedFromJson(json);

  Map<String, dynamic> toJson() => _$MessageDtoOutputQuotedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum MessageDtoOutputQuotedSenderTypeEnum {
@JsonValue(r'customer')
customer(r'customer'),
@JsonValue(r'ai_bot')
aiBot(r'ai_bot'),
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MessageDtoOutputQuotedSenderTypeEnum(this.value);

final String value;

@override
String toString() => value;
}



enum MessageDtoOutputQuotedTypeEnum {
@JsonValue(r'text')
text(r'text'),
@JsonValue(r'image')
image(r'image'),
@JsonValue(r'audio')
audio(r'audio'),
@JsonValue(r'document')
document(r'document'),
@JsonValue(r'template')
template(r'template'),
@JsonValue(r'interactive')
interactive(r'interactive'),
@JsonValue(r'video')
video(r'video'),
@JsonValue(r'location')
location(r'location'),
@JsonValue(r'sticker')
sticker(r'sticker'),
@JsonValue(r'contacts')
contacts(r'contacts'),
@JsonValue(r'reaction')
reaction(r'reaction'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MessageDtoOutputQuotedTypeEnum(this.value);

final String value;

@override
String toString() => value;
}
