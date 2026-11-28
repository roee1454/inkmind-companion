//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/messages_page_dto_output_messages_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'start_with_template_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StartWithTemplateResultDtoOutput {
  /// Returns a new [StartWithTemplateResultDtoOutput] instance.
  StartWithTemplateResultDtoOutput({

    required  this.conversationId,

    required  this.message,
  });

  @JsonKey(
    
    name: r'conversationId',
    required: true,
    includeIfNull: false,
  )


  final String conversationId;



  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final MessagesPageDtoOutputMessagesInner message;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StartWithTemplateResultDtoOutput &&
      other.conversationId == conversationId &&
      other.message == message;

    @override
    int get hashCode =>
        conversationId.hashCode +
        message.hashCode;

  factory StartWithTemplateResultDtoOutput.fromJson(Map<String, dynamic> json) => _$StartWithTemplateResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$StartWithTemplateResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

