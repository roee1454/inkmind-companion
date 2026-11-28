//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'delete_impact_result_dto_output_blockers_inner_one_of1.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteImpactResultDtoOutputBlockersInnerOneOf1 {
  /// Returns a new [DeleteImpactResultDtoOutputBlockersInnerOneOf1] instance.
  DeleteImpactResultDtoOutputBlockersInnerOneOf1({

    required  this.code,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnum.unknownDefaultOpenApi,
  )


  final DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnum code;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteImpactResultDtoOutputBlockersInnerOneOf1 &&
      other.code == code;

    @override
    int get hashCode =>
        code.hashCode;

  factory DeleteImpactResultDtoOutputBlockersInnerOneOf1.fromJson(Map<String, dynamic> json) => _$DeleteImpactResultDtoOutputBlockersInnerOneOf1FromJson(json);

  Map<String, dynamic> toJson() => _$DeleteImpactResultDtoOutputBlockersInnerOneOf1ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnum {
@JsonValue(r'last_owner')
lastOwner(r'last_owner'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnum(this.value);

final String value;

@override
String toString() => value;
}


