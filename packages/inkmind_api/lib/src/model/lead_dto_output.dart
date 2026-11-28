//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'lead_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LeadDtoOutput {
  /// Returns a new [LeadDtoOutput] instance.
  LeadDtoOutput({

    required  this.id,

    required  this.conversationId,

    required  this.name,

    required  this.phone,

    required  this.stage,

    required  this.source_,

    required  this.assignedStaffId,

    required  this.createdAt,

    required  this.updatedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'conversationId',
    required: true,
    includeIfNull: true,
  )


  final String? conversationId;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'stage',
    required: true,
    includeIfNull: false,
  unknownEnumValue: LeadDtoOutputStageEnum.unknownDefaultOpenApi,
  )


  final LeadDtoOutputStageEnum stage;



  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: true,
  )


  final String? source_;



  @JsonKey(
    
    name: r'assignedStaffId',
    required: true,
    includeIfNull: true,
  )


  final String? assignedStaffId;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'updatedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime updatedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LeadDtoOutput &&
      other.id == id &&
      other.conversationId == conversationId &&
      other.name == name &&
      other.phone == phone &&
      other.stage == stage &&
      other.source_ == source_ &&
      other.assignedStaffId == assignedStaffId &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

    @override
    int get hashCode =>
        id.hashCode +
        (conversationId == null ? 0 : conversationId.hashCode) +
        (name == null ? 0 : name.hashCode) +
        phone.hashCode +
        stage.hashCode +
        (source_ == null ? 0 : source_.hashCode) +
        (assignedStaffId == null ? 0 : assignedStaffId.hashCode) +
        createdAt.hashCode +
        updatedAt.hashCode;

  factory LeadDtoOutput.fromJson(Map<String, dynamic> json) => _$LeadDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$LeadDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum LeadDtoOutputStageEnum {
@JsonValue(r'NEW')
NEW(r'NEW'),
@JsonValue(r'WANTS_TO_BOOK')
WANTS_TO_BOOK(r'WANTS_TO_BOOK'),
@JsonValue(r'COLLECTING_INFO')
COLLECTING_INFO(r'COLLECTING_INFO'),
@JsonValue(r'WAITLIST')
WAITLIST(r'WAITLIST'),
@JsonValue(r'AWAIT_PRICE_OFFER')
AWAIT_PRICE_OFFER(r'AWAIT_PRICE_OFFER'),
@JsonValue(r'AWAIT_HEALTH_NOTICE')
AWAIT_HEALTH_NOTICE(r'AWAIT_HEALTH_NOTICE'),
@JsonValue(r'AWAIT_PAYMENT')
AWAIT_PAYMENT(r'AWAIT_PAYMENT'),
@JsonValue(r'AWAIT_FINAL_CONFIRMATION')
AWAIT_FINAL_CONFIRMATION(r'AWAIT_FINAL_CONFIRMATION'),
@JsonValue(r'AWAITING_APPOINTMENT')
AWAITING_APPOINTMENT(r'AWAITING_APPOINTMENT'),
@JsonValue(r'PROJECT_IN_PROGRESS')
PROJECT_IN_PROGRESS(r'PROJECT_IN_PROGRESS'),
@JsonValue(r'AWAIT_NPS_SCORE')
AWAIT_NPS_SCORE(r'AWAIT_NPS_SCORE'),
@JsonValue(r'COMPLETED')
COMPLETED(r'COMPLETED'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const LeadDtoOutputStageEnum(this.value);

final String value;

@override
String toString() => value;
}


