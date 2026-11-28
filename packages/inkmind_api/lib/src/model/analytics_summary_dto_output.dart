//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/analytics_summary_dto_output_artists_inner.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output_health.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output_source_breakdown_inner.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output_funnel_inner.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output_popular_styles_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analytics_summary_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsSummaryDtoOutput {
  /// Returns a new [AnalyticsSummaryDtoOutput] instance.
  AnalyticsSummaryDtoOutput({

    required  this.timeRange,

    required  this.totalLeads,

    required  this.totalBookedCustomers,

    required  this.overallConversionRate,

    required  this.totalRevenueIls,

    required  this.sourceBreakdown,

    required  this.funnel,

    required  this.artists,

    required  this.popularStyles,

    required  this.health,
  });

  @JsonKey(
    
    name: r'timeRange',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AnalyticsSummaryDtoOutputTimeRangeEnum.unknownDefaultOpenApi,
  )


  final AnalyticsSummaryDtoOutputTimeRangeEnum timeRange;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'totalLeads',
    required: true,
    includeIfNull: false,
  )


  final int totalLeads;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'totalBookedCustomers',
    required: true,
    includeIfNull: false,
  )


  final int totalBookedCustomers;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'overallConversionRate',
    required: true,
    includeIfNull: false,
  )


  final int overallConversionRate;



  @JsonKey(
    
    name: r'totalRevenueIls',
    required: true,
    includeIfNull: false,
  )


  final num totalRevenueIls;



  @JsonKey(
    
    name: r'sourceBreakdown',
    required: true,
    includeIfNull: false,
  )


  final List<AnalyticsSummaryDtoOutputSourceBreakdownInner> sourceBreakdown;



  @JsonKey(
    
    name: r'funnel',
    required: true,
    includeIfNull: false,
  )


  final List<AnalyticsSummaryDtoOutputFunnelInner> funnel;



  @JsonKey(
    
    name: r'artists',
    required: true,
    includeIfNull: false,
  )


  final List<AnalyticsSummaryDtoOutputArtistsInner> artists;



  @JsonKey(
    
    name: r'popularStyles',
    required: true,
    includeIfNull: false,
  )


  final List<AnalyticsSummaryDtoOutputPopularStylesInner> popularStyles;



  @JsonKey(
    
    name: r'health',
    required: true,
    includeIfNull: false,
  )


  final AnalyticsSummaryDtoOutputHealth health;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsSummaryDtoOutput &&
      other.timeRange == timeRange &&
      other.totalLeads == totalLeads &&
      other.totalBookedCustomers == totalBookedCustomers &&
      other.overallConversionRate == overallConversionRate &&
      other.totalRevenueIls == totalRevenueIls &&
      other.sourceBreakdown == sourceBreakdown &&
      other.funnel == funnel &&
      other.artists == artists &&
      other.popularStyles == popularStyles &&
      other.health == health;

    @override
    int get hashCode =>
        timeRange.hashCode +
        totalLeads.hashCode +
        totalBookedCustomers.hashCode +
        overallConversionRate.hashCode +
        totalRevenueIls.hashCode +
        sourceBreakdown.hashCode +
        funnel.hashCode +
        artists.hashCode +
        popularStyles.hashCode +
        health.hashCode;

  factory AnalyticsSummaryDtoOutput.fromJson(Map<String, dynamic> json) => _$AnalyticsSummaryDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsSummaryDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum AnalyticsSummaryDtoOutputTimeRangeEnum {
@JsonValue(r'30d')
n30d(r'30d'),
@JsonValue(r'this_month')
thisMonth(r'this_month'),
@JsonValue(r'last_month')
lastMonth(r'last_month'),
@JsonValue(r'all')
all(r'all'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AnalyticsSummaryDtoOutputTimeRangeEnum(this.value);

final String value;

@override
String toString() => value;
}


