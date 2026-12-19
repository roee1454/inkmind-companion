//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'google_start_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GoogleStartDto {
  /// Returns a new [GoogleStartDto] instance.
  GoogleStartDto({

    required  this.codeChallenge,

     this.returnTo,
  });

  @JsonKey(
    
    name: r'codeChallenge',
    required: true,
    includeIfNull: false,
  )


  final String codeChallenge;



  @JsonKey(
    
    name: r'returnTo',
    required: false,
    includeIfNull: false,
  unknownEnumValue: GoogleStartDtoReturnToEnum.unknownDefaultOpenApi,
  )


  final GoogleStartDtoReturnToEnum? returnTo;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GoogleStartDto &&
      other.codeChallenge == codeChallenge &&
      other.returnTo == returnTo;

    @override
    int get hashCode =>
        codeChallenge.hashCode +
        returnTo.hashCode;

  factory GoogleStartDto.fromJson(Map<String, dynamic> json) => _$GoogleStartDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GoogleStartDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum GoogleStartDtoReturnToEnum {
@JsonValue(r'web')
web(r'web'),
@JsonValue(r'app')
app(r'app'),
@JsonValue(r'oauth')
oauth(r'oauth'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const GoogleStartDtoReturnToEnum(this.value);

final String value;

@override
String toString() => value;
}


