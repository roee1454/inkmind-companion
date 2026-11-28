//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'delete_impact_result_dto_output_blockers_inner_one_of3.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteImpactResultDtoOutputBlockersInnerOneOf3 {
  /// Returns a new [DeleteImpactResultDtoOutputBlockersInnerOneOf3] instance.
  DeleteImpactResultDtoOutputBlockersInnerOneOf3({

    required  this.code,

    required  this.collection,

    required  this.count,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnum.unknownDefaultOpenApi,
  )


  final DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnum code;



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
    bool operator ==(Object other) => identical(this, other) || other is DeleteImpactResultDtoOutputBlockersInnerOneOf3 &&
      other.code == code &&
      other.collection == collection &&
      other.count == count;

    @override
    int get hashCode =>
        code.hashCode +
        collection.hashCode +
        count.hashCode;

  factory DeleteImpactResultDtoOutputBlockersInnerOneOf3.fromJson(Map<String, dynamic> json) => _$DeleteImpactResultDtoOutputBlockersInnerOneOf3FromJson(json);

  Map<String, dynamic> toJson() => _$DeleteImpactResultDtoOutputBlockersInnerOneOf3ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnum {
@JsonValue(r'restricted_relation')
restrictedRelation(r'restricted_relation'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnum(this.value);

final String value;

@override
String toString() => value;
}


