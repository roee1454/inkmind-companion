//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'active_project_result_dto_output_active_project_awaiting_close.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActiveProjectResultDtoOutputActiveProjectAwaitingClose {
  /// Returns a new [ActiveProjectResultDtoOutputActiveProjectAwaitingClose] instance.
  ActiveProjectResultDtoOutputActiveProjectAwaitingClose({

    required  this.appointmentId,

    required  this.kind,

    required  this.startTime,

    required  this.sessionNumber,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnum.unknownDefaultOpenApi,
  )


  final ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnum kind;



  @JsonKey(
    
    name: r'startTime',
    required: true,
    includeIfNull: false,
  )


  final DateTime startTime;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'sessionNumber',
    required: true,
    includeIfNull: true,
  )


  final int? sessionNumber;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActiveProjectResultDtoOutputActiveProjectAwaitingClose &&
      other.appointmentId == appointmentId &&
      other.kind == kind &&
      other.startTime == startTime &&
      other.sessionNumber == sessionNumber;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        kind.hashCode +
        startTime.hashCode +
        (sessionNumber == null ? 0 : sessionNumber.hashCode);

  factory ActiveProjectResultDtoOutputActiveProjectAwaitingClose.fromJson(Map<String, dynamic> json) => _$ActiveProjectResultDtoOutputActiveProjectAwaitingCloseFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveProjectResultDtoOutputActiveProjectAwaitingCloseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnum {
@JsonValue(r'consultation')
consultation(r'consultation'),
@JsonValue(r'session')
session(r'session'),
@JsonValue(r'touch_up')
touchUp(r'touch_up'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ActiveProjectResultDtoOutputActiveProjectAwaitingCloseKindEnum(this.value);

final String value;

@override
String toString() => value;
}


