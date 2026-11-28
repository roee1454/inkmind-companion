//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'unseen_count_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UnseenCountDtoOutput {
  /// Returns a new [UnseenCountDtoOutput] instance.
  UnseenCountDtoOutput({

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
    bool operator ==(Object other) => identical(this, other) || other is UnseenCountDtoOutput &&
      other.count == count;

    @override
    int get hashCode =>
        count.hashCode;

  factory UnseenCountDtoOutput.fromJson(Map<String, dynamic> json) => _$UnseenCountDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$UnseenCountDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

