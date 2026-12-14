//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'send_bot_draft_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendBotDraftDto {
  /// Returns a new [SendBotDraftDto] instance.
  SendBotDraftDto({

     this.text,
  });

  @JsonKey(
    
    name: r'text',
    required: false,
    includeIfNull: false,
  )


  final String? text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SendBotDraftDto &&
      other.text == text;

    @override
    int get hashCode =>
        text.hashCode;

  factory SendBotDraftDto.fromJson(Map<String, dynamic> json) => _$SendBotDraftDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SendBotDraftDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

