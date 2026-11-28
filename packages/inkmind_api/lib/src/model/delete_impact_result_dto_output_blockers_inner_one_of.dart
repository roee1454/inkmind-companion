//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of_appointments_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'delete_impact_result_dto_output_blockers_inner_one_of.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteImpactResultDtoOutputBlockersInnerOneOf {
  /// Returns a new [DeleteImpactResultDtoOutputBlockersInnerOneOf] instance.
  DeleteImpactResultDtoOutputBlockersInnerOneOf({

    required  this.code,

    required  this.appointments,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnum.unknownDefaultOpenApi,
  )


  final DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnum code;



  @JsonKey(
    
    name: r'appointments',
    required: true,
    includeIfNull: false,
  )


  final List<DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner> appointments;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteImpactResultDtoOutputBlockersInnerOneOf &&
      other.code == code &&
      other.appointments == appointments;

    @override
    int get hashCode =>
        code.hashCode +
        appointments.hashCode;

  factory DeleteImpactResultDtoOutputBlockersInnerOneOf.fromJson(Map<String, dynamic> json) => _$DeleteImpactResultDtoOutputBlockersInnerOneOfFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteImpactResultDtoOutputBlockersInnerOneOfToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnum {
@JsonValue(r'active_appointments')
activeAppointments(r'active_appointments'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnum(this.value);

final String value;

@override
String toString() => value;
}


