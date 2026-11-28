//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_summary_dto_output_funnel_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsSummaryDtoOutputFunnelInner {
  /// Returns a new [AnalyticsSummaryDtoOutputFunnelInner] instance.
  AnalyticsSummaryDtoOutputFunnelInner({

    required  this.id,

    required  this.label,

    required  this.sublabel,

    required  this.count,

    required  this.percentOfTotal,

    required  this.dropoffCount,

    required  this.dropoffPercent,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AnalyticsSummaryDtoOutputFunnelInnerIdEnum.unknownDefaultOpenApi,
  )


  final AnalyticsSummaryDtoOutputFunnelInnerIdEnum id;



  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



  @JsonKey(
    
    name: r'sublabel',
    required: true,
    includeIfNull: false,
  )


  final String sublabel;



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
    
    name: r'percentOfTotal',
    required: true,
    includeIfNull: false,
  )


  final int percentOfTotal;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'dropoffCount',
    required: true,
    includeIfNull: false,
  )


  final int dropoffCount;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'dropoffPercent',
    required: true,
    includeIfNull: false,
  )


  final int dropoffPercent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsSummaryDtoOutputFunnelInner &&
      other.id == id &&
      other.label == label &&
      other.sublabel == sublabel &&
      other.count == count &&
      other.percentOfTotal == percentOfTotal &&
      other.dropoffCount == dropoffCount &&
      other.dropoffPercent == dropoffPercent;

    @override
    int get hashCode =>
        id.hashCode +
        label.hashCode +
        sublabel.hashCode +
        count.hashCode +
        percentOfTotal.hashCode +
        dropoffCount.hashCode +
        dropoffPercent.hashCode;

  factory AnalyticsSummaryDtoOutputFunnelInner.fromJson(Map<String, dynamic> json) => _$AnalyticsSummaryDtoOutputFunnelInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsSummaryDtoOutputFunnelInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum AnalyticsSummaryDtoOutputFunnelInnerIdEnum {
@JsonValue(r'leads')
leads(r'leads'),
@JsonValue(r'quote')
quote(r'quote'),
@JsonValue(r'booked')
booked(r'booked'),
@JsonValue(r'completed')
completed(r'completed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AnalyticsSummaryDtoOutputFunnelInnerIdEnum(this.value);

final String value;

@override
String toString() => value;
}


