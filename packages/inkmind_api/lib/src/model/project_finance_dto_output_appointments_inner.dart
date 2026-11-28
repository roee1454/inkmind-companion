//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'project_finance_dto_output_appointments_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectFinanceDtoOutputAppointmentsInner {
  /// Returns a new [ProjectFinanceDtoOutputAppointmentsInner] instance.
  ProjectFinanceDtoOutputAppointmentsInner({

    required  this.id,

    required  this.kind,

    required  this.status,

    required  this.startTime,

    required  this.finalPrice,

    required  this.chargeWaived,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectFinanceDtoOutputAppointmentsInnerKindEnum.unknownDefaultOpenApi,
  )


  final ProjectFinanceDtoOutputAppointmentsInnerKindEnum kind;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectFinanceDtoOutputAppointmentsInnerStatusEnum.unknownDefaultOpenApi,
  )


  final ProjectFinanceDtoOutputAppointmentsInnerStatusEnum status;



  @JsonKey(
    
    name: r'startTime',
    required: true,
    includeIfNull: false,
  )


  final DateTime startTime;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'finalPrice',
    required: true,
    includeIfNull: true,
  )


  final int? finalPrice;



  @JsonKey(
    
    name: r'chargeWaived',
    required: true,
    includeIfNull: false,
  )


  final bool chargeWaived;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectFinanceDtoOutputAppointmentsInner &&
      other.id == id &&
      other.kind == kind &&
      other.status == status &&
      other.startTime == startTime &&
      other.finalPrice == finalPrice &&
      other.chargeWaived == chargeWaived;

    @override
    int get hashCode =>
        id.hashCode +
        kind.hashCode +
        status.hashCode +
        startTime.hashCode +
        (finalPrice == null ? 0 : finalPrice.hashCode) +
        chargeWaived.hashCode;

  factory ProjectFinanceDtoOutputAppointmentsInner.fromJson(Map<String, dynamic> json) => _$ProjectFinanceDtoOutputAppointmentsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectFinanceDtoOutputAppointmentsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectFinanceDtoOutputAppointmentsInnerKindEnum {
@JsonValue(r'consultation')
consultation(r'consultation'),
@JsonValue(r'session')
session(r'session'),
@JsonValue(r'touch_up')
touchUp(r'touch_up'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectFinanceDtoOutputAppointmentsInnerKindEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectFinanceDtoOutputAppointmentsInnerStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'confirmed')
confirmed(r'confirmed'),
@JsonValue(r'cancelled')
cancelled(r'cancelled'),
@JsonValue(r'completed')
completed(r'completed'),
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectFinanceDtoOutputAppointmentsInnerStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


