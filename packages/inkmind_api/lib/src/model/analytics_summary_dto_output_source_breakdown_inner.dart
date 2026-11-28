//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_summary_dto_output_source_breakdown_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsSummaryDtoOutputSourceBreakdownInner {
  /// Returns a new [AnalyticsSummaryDtoOutputSourceBreakdownInner] instance.
  AnalyticsSummaryDtoOutputSourceBreakdownInner({

    required  this.source_,

    required  this.label,

    required  this.count,

    required  this.percent,

    required  this.bookedCount,

    required  this.conversionRate,

    required  this.revenueIls,

     this.isTopConverting,
  });

  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: false,
  )


  final String source_;



  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'percent',
    required: true,
    includeIfNull: false,
  )


  final int percent;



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



  @JsonKey(
    
    name: r'isTopConverting',
    required: false,
    includeIfNull: false,
  )


  final bool? isTopConverting;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsSummaryDtoOutputSourceBreakdownInner &&
      other.source_ == source_ &&
      other.label == label &&
      other.count == count &&
      other.percent == percent &&
      other.bookedCount == bookedCount &&
      other.conversionRate == conversionRate &&
      other.revenueIls == revenueIls &&
      other.isTopConverting == isTopConverting;

    @override
    int get hashCode =>
        source_.hashCode +
        label.hashCode +
        count.hashCode +
        percent.hashCode +
        bookedCount.hashCode +
        conversionRate.hashCode +
        revenueIls.hashCode +
        isTopConverting.hashCode;

  factory AnalyticsSummaryDtoOutputSourceBreakdownInner.fromJson(Map<String, dynamic> json) => _$AnalyticsSummaryDtoOutputSourceBreakdownInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsSummaryDtoOutputSourceBreakdownInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

