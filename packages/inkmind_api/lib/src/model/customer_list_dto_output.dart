//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/customer_list_dto_output_items_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_list_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerListDtoOutput {
  /// Returns a new [CustomerListDtoOutput] instance.
  CustomerListDtoOutput({

    required  this.items,

    required  this.nextCursor,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<CustomerListDtoOutputItemsInner> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerListDtoOutput &&
      other.items == items &&
      other.nextCursor == nextCursor;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode);

  factory CustomerListDtoOutput.fromJson(Map<String, dynamic> json) => _$CustomerListDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerListDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

