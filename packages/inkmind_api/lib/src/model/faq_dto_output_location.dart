//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'faq_dto_output_location.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FaqDtoOutputLocation {
  /// Returns a new [FaqDtoOutputLocation] instance.
  FaqDtoOutputLocation({

    required  this.latitude,

    required  this.longitude,

    required  this.name,

    required  this.address,
  });

  @JsonKey(
    
    name: r'latitude',
    required: true,
    includeIfNull: false,
  )


  final num latitude;



  @JsonKey(
    
    name: r'longitude',
    required: true,
    includeIfNull: false,
  )


  final num longitude;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'address',
    required: true,
    includeIfNull: false,
  )


  final String address;





    @override
    bool operator ==(Object other) => identical(this, other) || other is FaqDtoOutputLocation &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.name == name &&
      other.address == address;

    @override
    int get hashCode =>
        latitude.hashCode +
        longitude.hashCode +
        name.hashCode +
        address.hashCode;

  factory FaqDtoOutputLocation.fromJson(Map<String, dynamic> json) => _$FaqDtoOutputLocationFromJson(json);

  Map<String, dynamic> toJson() => _$FaqDtoOutputLocationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

