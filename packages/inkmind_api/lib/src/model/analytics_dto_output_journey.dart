//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_dto_output_journey.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsDtoOutputJourney {
  /// Returns a new [AnalyticsDtoOutputJourney] instance.
  AnalyticsDtoOutputJourney({

    required  this.asked,

    required  this.quoted,

    required  this.reserved,

    required  this.booked,
  });

          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'asked',
    required: true,
    includeIfNull: false,
  )


  final int asked;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'quoted',
    required: true,
    includeIfNull: false,
  )


  final int quoted;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'reserved',
    required: true,
    includeIfNull: false,
  )


  final int reserved;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'booked',
    required: true,
    includeIfNull: false,
  )


  final int booked;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsDtoOutputJourney &&
      other.asked == asked &&
      other.quoted == quoted &&
      other.reserved == reserved &&
      other.booked == booked;

    @override
    int get hashCode =>
        asked.hashCode +
        quoted.hashCode +
        reserved.hashCode +
        booked.hashCode;

  factory AnalyticsDtoOutputJourney.fromJson(Map<String, dynamic> json) => _$AnalyticsDtoOutputJourneyFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsDtoOutputJourneyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

