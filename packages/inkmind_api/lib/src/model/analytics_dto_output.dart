//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/analytics_dto_output_sources_inner.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_artists_inner.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_styles_inner.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_best_source.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_journey.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_period.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_stops_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analytics_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsDtoOutput {
  /// Returns a new [AnalyticsDtoOutput] instance.
  AnalyticsDtoOutput({

    required  this.period,

    required  this.inquiries,

    required  this.simulatedExcluded,

    required  this.journey,

    required  this.sources,

    required  this.bestSource,

    required  this.stops,

    required  this.artists,

    required  this.styles,
  });

  @JsonKey(
    
    name: r'period',
    required: true,
    includeIfNull: false,
  )


  final AnalyticsDtoOutputPeriod period;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'inquiries',
    required: true,
    includeIfNull: false,
  )


  final int inquiries;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'simulatedExcluded',
    required: true,
    includeIfNull: false,
  )


  final int simulatedExcluded;



  @JsonKey(
    
    name: r'journey',
    required: true,
    includeIfNull: false,
  )


  final AnalyticsDtoOutputJourney journey;



  @JsonKey(
    
    name: r'sources',
    required: true,
    includeIfNull: false,
  )


  final List<AnalyticsDtoOutputSourcesInner> sources;



  @JsonKey(
    
    name: r'bestSource',
    required: true,
    includeIfNull: true,
  )


  final AnalyticsDtoOutputBestSource? bestSource;



  @JsonKey(
    
    name: r'stops',
    required: true,
    includeIfNull: false,
  )


  final List<AnalyticsDtoOutputStopsInner> stops;



  @JsonKey(
    
    name: r'artists',
    required: true,
    includeIfNull: false,
  )


  final List<AnalyticsDtoOutputArtistsInner> artists;



  @JsonKey(
    
    name: r'styles',
    required: true,
    includeIfNull: false,
  )


  final List<AnalyticsDtoOutputStylesInner> styles;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsDtoOutput &&
      other.period == period &&
      other.inquiries == inquiries &&
      other.simulatedExcluded == simulatedExcluded &&
      other.journey == journey &&
      other.sources == sources &&
      other.bestSource == bestSource &&
      other.stops == stops &&
      other.artists == artists &&
      other.styles == styles;

    @override
    int get hashCode =>
        period.hashCode +
        inquiries.hashCode +
        simulatedExcluded.hashCode +
        journey.hashCode +
        sources.hashCode +
        (bestSource == null ? 0 : bestSource.hashCode) +
        stops.hashCode +
        artists.hashCode +
        styles.hashCode;

  factory AnalyticsDtoOutput.fromJson(Map<String, dynamic> json) => _$AnalyticsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

