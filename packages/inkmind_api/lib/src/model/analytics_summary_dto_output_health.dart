//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_summary_dto_output_health.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsSummaryDtoOutputHealth {
  /// Returns a new [AnalyticsSummaryDtoOutputHealth] instance.
  AnalyticsSummaryDtoOutputHealth({

    required  this.avgTimeToBookHours,

    required  this.cancellationRate,

    required  this.cancelledAppointmentsCount,

    required  this.sketchAppointmentsCount,

    required  this.tattooAppointmentsCount,

    required  this.humanTakeoverRate,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'avgTimeToBookHours',
    required: true,
    includeIfNull: false,
  )


  final int avgTimeToBookHours;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'cancellationRate',
    required: true,
    includeIfNull: false,
  )


  final int cancellationRate;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'cancelledAppointmentsCount',
    required: true,
    includeIfNull: false,
  )


  final int cancelledAppointmentsCount;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'sketchAppointmentsCount',
    required: true,
    includeIfNull: false,
  )


  final int sketchAppointmentsCount;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'tattooAppointmentsCount',
    required: true,
    includeIfNull: false,
  )


  final int tattooAppointmentsCount;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'humanTakeoverRate',
    required: true,
    includeIfNull: false,
  )


  final int humanTakeoverRate;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsSummaryDtoOutputHealth &&
      other.avgTimeToBookHours == avgTimeToBookHours &&
      other.cancellationRate == cancellationRate &&
      other.cancelledAppointmentsCount == cancelledAppointmentsCount &&
      other.sketchAppointmentsCount == sketchAppointmentsCount &&
      other.tattooAppointmentsCount == tattooAppointmentsCount &&
      other.humanTakeoverRate == humanTakeoverRate;

    @override
    int get hashCode =>
        avgTimeToBookHours.hashCode +
        cancellationRate.hashCode +
        cancelledAppointmentsCount.hashCode +
        sketchAppointmentsCount.hashCode +
        tattooAppointmentsCount.hashCode +
        humanTakeoverRate.hashCode;

  factory AnalyticsSummaryDtoOutputHealth.fromJson(Map<String, dynamic> json) => _$AnalyticsSummaryDtoOutputHealthFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsSummaryDtoOutputHealthToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

