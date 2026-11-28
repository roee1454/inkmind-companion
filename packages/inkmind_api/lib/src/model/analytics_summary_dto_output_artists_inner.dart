//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_summary_dto_output_artists_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsSummaryDtoOutputArtistsInner {
  /// Returns a new [AnalyticsSummaryDtoOutputArtistsInner] instance.
  AnalyticsSummaryDtoOutputArtistsInner({

    required  this.staffId,

    required  this.name,

    required  this.leadsCount,

    required  this.bookedCount,

    required  this.conversionRate,

    required  this.revenueIls,
  });

  @JsonKey(
    
    name: r'staffId',
    required: true,
    includeIfNull: false,
  )


  final String staffId;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'leadsCount',
    required: true,
    includeIfNull: false,
  )


  final int leadsCount;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'bookedCount',
    required: true,
    includeIfNull: false,
  )


  final int bookedCount;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'conversionRate',
    required: true,
    includeIfNull: false,
  )


  final int conversionRate;



  @JsonKey(
    
    name: r'revenueIls',
    required: true,
    includeIfNull: false,
  )


  final num revenueIls;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsSummaryDtoOutputArtistsInner &&
      other.staffId == staffId &&
      other.name == name &&
      other.leadsCount == leadsCount &&
      other.bookedCount == bookedCount &&
      other.conversionRate == conversionRate &&
      other.revenueIls == revenueIls;

    @override
    int get hashCode =>
        staffId.hashCode +
        name.hashCode +
        leadsCount.hashCode +
        bookedCount.hashCode +
        conversionRate.hashCode +
        revenueIls.hashCode;

  factory AnalyticsSummaryDtoOutputArtistsInner.fromJson(Map<String, dynamic> json) => _$AnalyticsSummaryDtoOutputArtistsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsSummaryDtoOutputArtistsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

