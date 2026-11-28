//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'holiday_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HolidayDtoOutput {
  /// Returns a new [HolidayDtoOutput] instance.
  HolidayDtoOutput({

    required  this.title,

    required  this.date,

    required  this.hebrew,
  });

  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



  @JsonKey(
    
    name: r'hebrew',
    required: true,
    includeIfNull: false,
  )


  final String hebrew;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HolidayDtoOutput &&
      other.title == title &&
      other.date == date &&
      other.hebrew == hebrew;

    @override
    int get hashCode =>
        title.hashCode +
        date.hashCode +
        hebrew.hashCode;

  factory HolidayDtoOutput.fromJson(Map<String, dynamic> json) => _$HolidayDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$HolidayDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

