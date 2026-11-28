//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'mark_lost_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MarkLostDto {
  /// Returns a new [MarkLostDto] instance.
  MarkLostDto({

    required  this.reason,

     this.note,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MarkLostDtoReasonEnum.unknownDefaultOpenApi,
  )


  final MarkLostDtoReasonEnum reason;



  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: false,
  )


  final String? note;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MarkLostDto &&
      other.reason == reason &&
      other.note == note;

    @override
    int get hashCode =>
        reason.hashCode +
        note.hashCode;

  factory MarkLostDto.fromJson(Map<String, dynamic> json) => _$MarkLostDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MarkLostDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum MarkLostDtoReasonEnum {
@JsonValue(r'price')
price(r'price'),
@JsonValue(r'no_response')
noResponse(r'no_response'),
@JsonValue(r'chose_other_studio')
choseOtherStudio(r'chose_other_studio'),
@JsonValue(r'customer_cancelled')
customerCancelled(r'customer_cancelled'),
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MarkLostDtoReasonEnum(this.value);

final String value;

@override
String toString() => value;
}


