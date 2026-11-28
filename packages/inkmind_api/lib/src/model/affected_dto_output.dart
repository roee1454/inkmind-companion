//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'affected_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AffectedDtoOutput {
  /// Returns a new [AffectedDtoOutput] instance.
  AffectedDtoOutput({

    required  this.affected,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'affected',
    required: true,
    includeIfNull: false,
  )


  final int affected;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AffectedDtoOutput &&
      other.affected == affected;

    @override
    int get hashCode =>
        affected.hashCode;

  factory AffectedDtoOutput.fromJson(Map<String, dynamic> json) => _$AffectedDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$AffectedDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

