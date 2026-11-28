//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'delete_impact_result_dto_output_items_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeleteImpactResultDtoOutputItemsInner {
  /// Returns a new [DeleteImpactResultDtoOutputItemsInner] instance.
  DeleteImpactResultDtoOutputItemsInner({

    required  this.collection,

    required  this.policy,

    required  this.count,
  });

  @JsonKey(
    
    name: r'collection',
    required: true,
    includeIfNull: false,
  )


  final String collection;



  @JsonKey(
    
    name: r'policy',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeleteImpactResultDtoOutputItemsInnerPolicyEnum.unknownDefaultOpenApi,
  )


  final DeleteImpactResultDtoOutputItemsInnerPolicyEnum policy;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeleteImpactResultDtoOutputItemsInner &&
      other.collection == collection &&
      other.policy == policy &&
      other.count == count;

    @override
    int get hashCode =>
        collection.hashCode +
        policy.hashCode +
        count.hashCode;

  factory DeleteImpactResultDtoOutputItemsInner.fromJson(Map<String, dynamic> json) => _$DeleteImpactResultDtoOutputItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteImpactResultDtoOutputItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DeleteImpactResultDtoOutputItemsInnerPolicyEnum {
@JsonValue(r'cascade')
cascade(r'cascade'),
@JsonValue(r'nullify')
nullify(r'nullify'),
@JsonValue(r'restrict')
restrict(r'restrict'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeleteImpactResultDtoOutputItemsInnerPolicyEnum(this.value);

final String value;

@override
String toString() => value;
}


