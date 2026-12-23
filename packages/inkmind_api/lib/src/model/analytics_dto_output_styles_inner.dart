//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_dto_output_styles_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsDtoOutputStylesInner {
  /// Returns a new [AnalyticsDtoOutputStylesInner] instance.
  AnalyticsDtoOutputStylesInner({

    required  this.style,

    required  this.inquiries,
  });

  @JsonKey(
    
    name: r'style',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AnalyticsDtoOutputStylesInnerStyleEnum.unknownDefaultOpenApi,
  )


  final AnalyticsDtoOutputStylesInnerStyleEnum style;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'inquiries',
    required: true,
    includeIfNull: false,
  )


  final int inquiries;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsDtoOutputStylesInner &&
      other.style == style &&
      other.inquiries == inquiries;

    @override
    int get hashCode =>
        style.hashCode +
        inquiries.hashCode;

  factory AnalyticsDtoOutputStylesInner.fromJson(Map<String, dynamic> json) => _$AnalyticsDtoOutputStylesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsDtoOutputStylesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum AnalyticsDtoOutputStylesInnerStyleEnum {
@JsonValue(r'fine_line')
fineLine(r'fine_line'),
@JsonValue(r'lettering')
lettering(r'lettering'),
@JsonValue(r'realism')
realism(r'realism'),
@JsonValue(r'traditional')
traditional(r'traditional'),
@JsonValue(r'blackwork')
blackwork(r'blackwork'),
@JsonValue(r'geometric')
geometric(r'geometric'),
@JsonValue(r'watercolor')
watercolor(r'watercolor'),
@JsonValue(r'anime')
anime(r'anime'),
@JsonValue(r'japanese')
japanese(r'japanese'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unspecified')
unspecified(r'unspecified'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AnalyticsDtoOutputStylesInnerStyleEnum(this.value);

final String value;

@override
String toString() => value;
}


