//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'google_exchange_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GoogleExchangeDto {
  /// Returns a new [GoogleExchangeDto] instance.
  GoogleExchangeDto({

    required  this.code,

    required  this.codeVerifier,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'codeVerifier',
    required: true,
    includeIfNull: false,
  )


  final String codeVerifier;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GoogleExchangeDto &&
      other.code == code &&
      other.codeVerifier == codeVerifier;

    @override
    int get hashCode =>
        code.hashCode +
        codeVerifier.hashCode;

  factory GoogleExchangeDto.fromJson(Map<String, dynamic> json) => _$GoogleExchangeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GoogleExchangeDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

