//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_closure_group_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateClosureGroupDto {
  /// Returns a new [UpdateClosureGroupDto] instance.
  UpdateClosureGroupDto({

    required  this.ids,

    required  this.reason,
  });

  @JsonKey(
    
    name: r'ids',
    required: true,
    includeIfNull: false,
  )


  final List<String> ids;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: true,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateClosureGroupDto &&
      other.ids == ids &&
      other.reason == reason;

    @override
    int get hashCode =>
        ids.hashCode +
        (reason == null ? 0 : reason.hashCode);

  factory UpdateClosureGroupDto.fromJson(Map<String, dynamic> json) => _$UpdateClosureGroupDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateClosureGroupDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

