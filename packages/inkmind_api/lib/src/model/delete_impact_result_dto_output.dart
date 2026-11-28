//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_items_inner.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'delete_impact_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteImpactResultDtoOutput {
  /// Returns a new [DeleteImpactResultDtoOutput] instance.
  DeleteImpactResultDtoOutput({

    required  this.status,

     this.label,

     this.items,

     this.blockers,
  });

  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeleteImpactResultDtoOutputStatusEnum.unknownDefaultOpenApi,
  )


  final DeleteImpactResultDtoOutputStatusEnum status;



  @JsonKey(
    
    name: r'label',
    required: false,
    includeIfNull: false,
  )


  final String? label;



  @JsonKey(
    
    name: r'items',
    required: false,
    includeIfNull: false,
  )


  final List<DeleteImpactResultDtoOutputItemsInner>? items;



  @JsonKey(
    
    name: r'blockers',
    required: false,
    includeIfNull: false,
  )


  final List<DeleteImpactResultDtoOutputBlockersInner>? blockers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteImpactResultDtoOutput &&
      other.status == status &&
      other.label == label &&
      other.items == items &&
      other.blockers == blockers;

    @override
    int get hashCode =>
        status.hashCode +
        label.hashCode +
        items.hashCode +
        blockers.hashCode;

  factory DeleteImpactResultDtoOutput.fromJson(Map<String, dynamic> json) => _$DeleteImpactResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteImpactResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DeleteImpactResultDtoOutputStatusEnum {
@JsonValue(r'ok')
ok(r'ok'),
@JsonValue(r'not_found')
notFound(r'not_found'),
@JsonValue(r'forbidden')
forbidden(r'forbidden'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeleteImpactResultDtoOutputStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


