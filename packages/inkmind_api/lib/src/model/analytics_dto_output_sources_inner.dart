//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_dto_output_sources_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsDtoOutputSourcesInner {
  /// Returns a new [AnalyticsDtoOutputSourcesInner] instance.
  AnalyticsDtoOutputSourcesInner({

    required  this.source_,

    required  this.inquiries,

    required  this.booked,
  });

  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AnalyticsDtoOutputSourcesInnerSource_Enum.unknownDefaultOpenApi,
  )


  final AnalyticsDtoOutputSourcesInnerSource_Enum source_;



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
    
    name: r'booked',
    required: true,
    includeIfNull: false,
  )


  final int booked;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsDtoOutputSourcesInner &&
      other.source_ == source_ &&
      other.inquiries == inquiries &&
      other.booked == booked;

    @override
    int get hashCode =>
        source_.hashCode +
        inquiries.hashCode +
        booked.hashCode;

  factory AnalyticsDtoOutputSourcesInner.fromJson(Map<String, dynamic> json) => _$AnalyticsDtoOutputSourcesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsDtoOutputSourcesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum AnalyticsDtoOutputSourcesInnerSource_Enum {
@JsonValue(r'instagram')
instagram(r'instagram'),
@JsonValue(r'tiktok')
tiktok(r'tiktok'),
@JsonValue(r'facebook')
facebook(r'facebook'),
@JsonValue(r'google')
google(r'google'),
@JsonValue(r'website')
website(r'website'),
@JsonValue(r'referral')
referral(r'referral'),
@JsonValue(r'walk-in')
walkIn(r'walk-in'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown')
unknown(r'unknown'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AnalyticsDtoOutputSourcesInnerSource_Enum(this.value);

final String value;

@override
String toString() => value;
}


