//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'blacklist_customer_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlacklistCustomerDto {
  /// Returns a new [BlacklistCustomerDto] instance.
  BlacklistCustomerDto({

    required  this.reason,

     this.note,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BlacklistCustomerDtoReasonEnum.unknownDefaultOpenApi,
  )


  final BlacklistCustomerDtoReasonEnum reason;



  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: false,
  )


  final String? note;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BlacklistCustomerDto &&
      other.reason == reason &&
      other.note == note;

    @override
    int get hashCode =>
        reason.hashCode +
        (note == null ? 0 : note.hashCode);

  factory BlacklistCustomerDto.fromJson(Map<String, dynamic> json) => _$BlacklistCustomerDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BlacklistCustomerDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BlacklistCustomerDtoReasonEnum {
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'abusive')
abusive(r'abusive'),
@JsonValue(r'unpleasant')
unpleasant(r'unpleasant'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BlacklistCustomerDtoReasonEnum(this.value);

final String value;

@override
String toString() => value;
}


