//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of_appointments_inner.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of2.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of3.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of1.dart';
import 'package:json_annotation/json_annotation.dart';

part 'delete_impact_result_dto_output_blockers_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteImpactResultDtoOutputBlockersInner {
  /// Returns a new [DeleteImpactResultDtoOutputBlockersInner] instance.
  DeleteImpactResultDtoOutputBlockersInner({

    required  this.code,

    required  this.appointments,

    required  this.collection,

    required  this.count,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeleteImpactResultDtoOutputBlockersInnerCodeEnum.unknownDefaultOpenApi,
  )


  final DeleteImpactResultDtoOutputBlockersInnerCodeEnum code;



  @JsonKey(
    
    name: r'appointments',
    required: true,
    includeIfNull: false,
  )


  final List<DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner> appointments;



  @JsonKey(
    
    name: r'collection',
    required: true,
    includeIfNull: false,
  )


  final String collection;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteImpactResultDtoOutputBlockersInner &&
      other.code == code &&
      other.appointments == appointments &&
      other.collection == collection &&
      other.count == count;

    @override
    int get hashCode =>
        code.hashCode +
        appointments.hashCode +
        collection.hashCode +
        count.hashCode;

  factory DeleteImpactResultDtoOutputBlockersInner.fromJson(Map<String, dynamic> json) => _$DeleteImpactResultDtoOutputBlockersInnerFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteImpactResultDtoOutputBlockersInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DeleteImpactResultDtoOutputBlockersInnerCodeEnum {
@JsonValue(r'restricted_relation')
restrictedRelation(r'restricted_relation'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeleteImpactResultDtoOutputBlockersInnerCodeEnum(this.value);

final String value;

@override
String toString() => value;
}


