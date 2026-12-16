//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'send_message_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendMessageDto {
  /// Returns a new [SendMessageDto] instance.
  SendMessageDto({

    required  this.body,

     this.replyToWamid,

     this.clientId,
  });

  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



  @JsonKey(
    
    name: r'replyToWamid',
    required: false,
    includeIfNull: false,
  )


  final String? replyToWamid;



  @JsonKey(
    
    name: r'clientId',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SendMessageDto &&
      other.body == body &&
      other.replyToWamid == replyToWamid &&
      other.clientId == clientId;

    @override
    int get hashCode =>
        body.hashCode +
        (replyToWamid == null ? 0 : replyToWamid.hashCode) +
        clientId.hashCode;

  factory SendMessageDto.fromJson(Map<String, dynamic> json) => _$SendMessageDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SendMessageDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

