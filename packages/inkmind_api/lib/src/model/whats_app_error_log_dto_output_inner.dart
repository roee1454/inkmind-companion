//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'whats_app_error_log_dto_output_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WhatsAppErrorLogDtoOutputInner {
  /// Returns a new [WhatsAppErrorLogDtoOutputInner] instance.
  WhatsAppErrorLogDtoOutputInner({

    required  this.id,

    required  this.source_,

    required  this.message,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: false,
  unknownEnumValue: WhatsAppErrorLogDtoOutputInnerSource_Enum.unknownDefaultOpenApi,
  )


  final WhatsAppErrorLogDtoOutputInnerSource_Enum source_;



  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WhatsAppErrorLogDtoOutputInner &&
      other.id == id &&
      other.source_ == source_ &&
      other.message == message &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        source_.hashCode +
        message.hashCode +
        createdAt.hashCode;

  factory WhatsAppErrorLogDtoOutputInner.fromJson(Map<String, dynamic> json) => _$WhatsAppErrorLogDtoOutputInnerFromJson(json);

  Map<String, dynamic> toJson() => _$WhatsAppErrorLogDtoOutputInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum WhatsAppErrorLogDtoOutputInnerSource_Enum {
@JsonValue(r'webhook_signature')
webhookSignature(r'webhook_signature'),
@JsonValue(r'webhook_processing')
webhookProcessing(r'webhook_processing'),
@JsonValue(r'test_connection')
testConnection(r'test_connection'),
@JsonValue(r'conversation_turn_queue')
conversationTurnQueue(r'conversation_turn_queue'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const WhatsAppErrorLogDtoOutputInnerSource_Enum(this.value);

final String value;

@override
String toString() => value;
}


