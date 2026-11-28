//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/checklist_dto_output_items_value.dart';
import 'package:json_annotation/json_annotation.dart';

part 'checklist_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChecklistDtoOutput {
  /// Returns a new [ChecklistDtoOutput] instance.
  ChecklistDtoOutput({

    required  this.items,

    required  this.cardDismissed,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final Map<String, ChecklistDtoOutputItemsValue> items;



  @JsonKey(
    
    name: r'cardDismissed',
    required: true,
    includeIfNull: false,
  )


  final bool cardDismissed;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChecklistDtoOutput &&
      other.items == items &&
      other.cardDismissed == cardDismissed;

    @override
    int get hashCode =>
        items.hashCode +
        cardDismissed.hashCode;

  factory ChecklistDtoOutput.fromJson(Map<String, dynamic> json) => _$ChecklistDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ChecklistDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

