//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/passkey_list_dto_output_items_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'passkey_list_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasskeyListDtoOutput {
  /// Returns a new [PasskeyListDtoOutput] instance.
  PasskeyListDtoOutput({

    required  this.items,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<PasskeyListDtoOutputItemsInner> items;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasskeyListDtoOutput &&
      other.items == items;

    @override
    int get hashCode =>
        items.hashCode;

  factory PasskeyListDtoOutput.fromJson(Map<String, dynamic> json) => _$PasskeyListDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyListDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

