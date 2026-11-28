//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_summary_dto_output_popular_styles_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsSummaryDtoOutputPopularStylesInner {
  /// Returns a new [AnalyticsSummaryDtoOutputPopularStylesInner] instance.
  AnalyticsSummaryDtoOutputPopularStylesInner({

    required  this.styleKey,

    required  this.label,

    required  this.count,

    required  this.percent,
  });

  @JsonKey(
    
    name: r'styleKey',
    required: true,
    includeIfNull: false,
  )


  final String styleKey;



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





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsSummaryDtoOutputPopularStylesInner &&
      other.styleKey == styleKey &&
      other.label == label &&
      other.count == count &&
      other.percent == percent;

    @override
    int get hashCode =>
        styleKey.hashCode +
        label.hashCode +
        count.hashCode +
        percent.hashCode;

  factory AnalyticsSummaryDtoOutputPopularStylesInner.fromJson(Map<String, dynamic> json) => _$AnalyticsSummaryDtoOutputPopularStylesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsSummaryDtoOutputPopularStylesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

