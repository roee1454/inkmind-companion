//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/messages_page_dto_output_messages_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'messages_page_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessagesPageDtoOutput {
  /// Returns a new [MessagesPageDtoOutput] instance.
  MessagesPageDtoOutput({

    required  this.messages,

    required  this.hasMore,
  });

  @JsonKey(
    
    name: r'messages',
    required: true,
    includeIfNull: false,
  )


  final List<MessagesPageDtoOutputMessagesInner> messages;



  @JsonKey(
    
    name: r'hasMore',
    required: true,
    includeIfNull: false,
  )


  final bool hasMore;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessagesPageDtoOutput &&
      other.messages == messages &&
      other.hasMore == hasMore;

    @override
    int get hashCode =>
        messages.hashCode +
        hasMore.hashCode;

  factory MessagesPageDtoOutput.fromJson(Map<String, dynamic> json) => _$MessagesPageDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$MessagesPageDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

