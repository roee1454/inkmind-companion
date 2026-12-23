//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'customer_dto_output_blacklist.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerDtoOutputBlacklist {
  /// Returns a new [CustomerDtoOutputBlacklist] instance.
  CustomerDtoOutputBlacklist({

    required  this.reason,

    required  this.note,

    required  this.since,

    required  this.by,

    required  this.staffId,

    required  this.staffName,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerDtoOutputBlacklistReasonEnum.unknownDefaultOpenApi,
  )


  final CustomerDtoOutputBlacklistReasonEnum reason;



  @JsonKey(
    
    name: r'note',
    required: true,
    includeIfNull: true,
  )


  final String? note;



  @JsonKey(
    
    name: r'since',
    required: true,
    includeIfNull: false,
  )


  final DateTime since;



  @JsonKey(
    
    name: r'by',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerDtoOutputBlacklistByEnum.unknownDefaultOpenApi,
  )


  final CustomerDtoOutputBlacklistByEnum by;



  @JsonKey(
    
    name: r'staffId',
    required: true,
    includeIfNull: true,
  )


  final String? staffId;



  @JsonKey(
    
    name: r'staffName',
    required: true,
    includeIfNull: true,
  )


  final String? staffName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerDtoOutputBlacklist &&
      other.reason == reason &&
      other.note == note &&
      other.since == since &&
      other.by == by &&
      other.staffId == staffId &&
      other.staffName == staffName;

    @override
    int get hashCode =>
        reason.hashCode +
        (note == null ? 0 : note.hashCode) +
        since.hashCode +
        by.hashCode +
        (staffId == null ? 0 : staffId.hashCode) +
        (staffName == null ? 0 : staffName.hashCode);

  factory CustomerDtoOutputBlacklist.fromJson(Map<String, dynamic> json) => _$CustomerDtoOutputBlacklistFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerDtoOutputBlacklistToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CustomerDtoOutputBlacklistReasonEnum {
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

const CustomerDtoOutputBlacklistReasonEnum(this.value);

final String value;

@override
String toString() => value;
}



enum CustomerDtoOutputBlacklistByEnum {
@JsonValue(r'staff')
staff(r'staff'),
@JsonValue(r'bot')
bot(r'bot'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CustomerDtoOutputBlacklistByEnum(this.value);

final String value;

@override
String toString() => value;
}


