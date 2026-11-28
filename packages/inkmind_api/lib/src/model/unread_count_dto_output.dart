//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'unread_count_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UnreadCountDtoOutput {
  /// Returns a new [UnreadCountDtoOutput] instance.
  UnreadCountDtoOutput({

    required  this.count,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UnreadCountDtoOutput &&
      other.count == count;

    @override
    int get hashCode =>
        count.hashCode;

  factory UnreadCountDtoOutput.fromJson(Map<String, dynamic> json) => _$UnreadCountDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$UnreadCountDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

