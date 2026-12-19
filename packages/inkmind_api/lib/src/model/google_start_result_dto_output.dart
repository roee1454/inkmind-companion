//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'google_start_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GoogleStartResultDtoOutput {
  /// Returns a new [GoogleStartResultDtoOutput] instance.
  GoogleStartResultDtoOutput({

    required  this.url,
  });

  @JsonKey(
    
    name: r'url',
    required: true,
    includeIfNull: false,
  )


  final String url;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GoogleStartResultDtoOutput &&
      other.url == url;

    @override
    int get hashCode =>
        url.hashCode;

  factory GoogleStartResultDtoOutput.fromJson(Map<String, dynamic> json) => _$GoogleStartResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$GoogleStartResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

