//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'analytics_dto_output_artists_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyticsDtoOutputArtistsInner {
  /// Returns a new [AnalyticsDtoOutputArtistsInner] instance.
  AnalyticsDtoOutputArtistsInner({

    required  this.staffId,

    required  this.name,

    required  this.inquiries,

    required  this.booked,
  });

  @JsonKey(
    
    name: r'staffId',
    required: true,
    includeIfNull: true,
  )


  final String? staffId;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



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
    bool operator ==(Object other) => identical(this, other) || other is AnalyticsDtoOutputArtistsInner &&
      other.staffId == staffId &&
      other.name == name &&
      other.inquiries == inquiries &&
      other.booked == booked;

    @override
    int get hashCode =>
        (staffId == null ? 0 : staffId.hashCode) +
        (name == null ? 0 : name.hashCode) +
        inquiries.hashCode +
        booked.hashCode;

  factory AnalyticsDtoOutputArtistsInner.fromJson(Map<String, dynamic> json) => _$AnalyticsDtoOutputArtistsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsDtoOutputArtistsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

