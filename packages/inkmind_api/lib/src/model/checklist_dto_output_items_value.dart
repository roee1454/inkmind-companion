//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'checklist_dto_output_items_value.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChecklistDtoOutputItemsValue {
  /// Returns a new [ChecklistDtoOutputItemsValue] instance.
  ChecklistDtoOutputItemsValue({

    required  this.dismissed,
  });

  @JsonKey(
    
    name: r'dismissed',
    required: true,
    includeIfNull: false,
  )


  final bool dismissed;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChecklistDtoOutputItemsValue &&
      other.dismissed == dismissed;

    @override
    int get hashCode =>
        dismissed.hashCode;

  factory ChecklistDtoOutputItemsValue.fromJson(Map<String, dynamic> json) => _$ChecklistDtoOutputItemsValueFromJson(json);

  Map<String, dynamic> toJson() => _$ChecklistDtoOutputItemsValueToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

