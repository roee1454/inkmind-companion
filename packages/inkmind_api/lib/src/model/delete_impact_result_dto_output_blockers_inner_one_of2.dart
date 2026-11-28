//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'delete_impact_result_dto_output_blockers_inner_one_of2.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteImpactResultDtoOutputBlockersInnerOneOf2 {
  /// Returns a new [DeleteImpactResultDtoOutputBlockersInnerOneOf2] instance.
  DeleteImpactResultDtoOutputBlockersInnerOneOf2({

    required  this.code,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnum.unknownDefaultOpenApi,
  )


  final DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnum code;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteImpactResultDtoOutputBlockersInnerOneOf2 &&
      other.code == code;

    @override
    int get hashCode =>
        code.hashCode;

  factory DeleteImpactResultDtoOutputBlockersInnerOneOf2.fromJson(Map<String, dynamic> json) => _$DeleteImpactResultDtoOutputBlockersInnerOneOf2FromJson(json);

  Map<String, dynamic> toJson() => _$DeleteImpactResultDtoOutputBlockersInnerOneOf2ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnum {
@JsonValue(r'self_delete')
selfDelete(r'self_delete'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnum(this.value);

final String value;

@override
String toString() => value;
}


