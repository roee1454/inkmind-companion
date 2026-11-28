//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/create_closures_batch_dto_items_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_closures_batch_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateClosuresBatchDto {
  /// Returns a new [CreateClosuresBatchDto] instance.
  CreateClosuresBatchDto({

    required  this.items,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<CreateClosuresBatchDtoItemsInner> items;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateClosuresBatchDto &&
      other.items == items;

    @override
    int get hashCode =>
        items.hashCode;

  factory CreateClosuresBatchDto.fromJson(Map<String, dynamic> json) => _$CreateClosuresBatchDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateClosuresBatchDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

