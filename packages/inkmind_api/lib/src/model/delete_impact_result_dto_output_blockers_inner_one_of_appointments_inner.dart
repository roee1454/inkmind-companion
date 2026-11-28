//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'delete_impact_result_dto_output_blockers_inner_one_of_appointments_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner {
  /// Returns a new [DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner] instance.
  DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner({

    required  this.id,

    required  this.startTime,

    required  this.status,

    required  this.staffName,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'startTime',
    required: true,
    includeIfNull: false,
  )


  final DateTime startTime;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final String status;



  @JsonKey(
    
    name: r'staffName',
    required: true,
    includeIfNull: true,
  )


  final String? staffName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner &&
      other.id == id &&
      other.startTime == startTime &&
      other.status == status &&
      other.staffName == staffName;

    @override
    int get hashCode =>
        id.hashCode +
        startTime.hashCode +
        status.hashCode +
        (staffName == null ? 0 : staffName.hashCode);

  factory DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner.fromJson(Map<String, dynamic> json) => _$DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

