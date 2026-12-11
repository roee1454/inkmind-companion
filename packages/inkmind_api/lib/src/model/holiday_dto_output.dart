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

    required  this.key,

    required  this.title,

    required  this.hebrew,

    required  this.date,

    required  this.days,

    required  this.minor,

    required  this.closed,
  });

  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'hebrew',
    required: true,
    includeIfNull: false,
  )


  final String hebrew;



  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'days',
    required: true,
    includeIfNull: false,
  )


  final int days;



  @JsonKey(
    
    name: r'minor',
    required: true,
    includeIfNull: false,
  )


  final bool minor;



  @JsonKey(
    
    name: r'closed',
    required: true,
    includeIfNull: false,
  )


  final bool closed;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HolidayDtoOutput &&
      other.key == key &&
      other.title == title &&
      other.hebrew == hebrew &&
      other.date == date &&
      other.days == days &&
      other.minor == minor &&
      other.closed == closed;

    @override
    int get hashCode =>
        key.hashCode +
        title.hashCode +
        hebrew.hashCode +
        date.hashCode +
        days.hashCode +
        minor.hashCode +
        closed.hashCode;

  factory HolidayDtoOutput.fromJson(Map<String, dynamic> json) => _$HolidayDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$HolidayDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

