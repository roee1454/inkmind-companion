//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'send_mcp_message_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendMcpMessageDto {
  /// Returns a new [SendMcpMessageDto] instance.
  SendMcpMessageDto({

    required  this.text,
  });

  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SendMcpMessageDto &&
      other.text == text;

    @override
    int get hashCode =>
        text.hashCode;

  factory SendMcpMessageDto.fromJson(Map<String, dynamic> json) => _$SendMcpMessageDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SendMcpMessageDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

