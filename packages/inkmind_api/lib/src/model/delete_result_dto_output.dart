//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'delete_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteResultDtoOutput {
  /// Returns a new [DeleteResultDtoOutput] instance.
  DeleteResultDtoOutput({

    required  this.status,

     this.label,

     this.blocker,
  });

  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeleteResultDtoOutputStatusEnum.unknownDefaultOpenApi,
  )


  final DeleteResultDtoOutputStatusEnum status;



  @JsonKey(
    
    name: r'label',
    required: false,
    includeIfNull: false,
  )


  final String? label;



  @JsonKey(
    
    name: r'blocker',
    required: false,
    includeIfNull: false,
  )


  final DeleteImpactResultDtoOutputBlockersInner? blocker;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteResultDtoOutput &&
      other.status == status &&
      other.label == label &&
      other.blocker == blocker;

    @override
    int get hashCode =>
        status.hashCode +
        label.hashCode +
        blocker.hashCode;

  factory DeleteResultDtoOutput.fromJson(Map<String, dynamic> json) => _$DeleteResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DeleteResultDtoOutputStatusEnum {
@JsonValue(r'deleted')
deleted(r'deleted'),
@JsonValue(r'not_found')
notFound(r'not_found'),
@JsonValue(r'forbidden')
forbidden(r'forbidden'),
@JsonValue(r'blocked')
blocked(r'blocked'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeleteResultDtoOutputStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


