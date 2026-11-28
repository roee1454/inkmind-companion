//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'notification_selector_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationSelectorDto {
  /// Returns a new [NotificationSelectorDto] instance.
  NotificationSelectorDto({

     this.ids,

     this.kind,

     this.all,
  });

  @JsonKey(
    
    name: r'ids',
    required: false,
    includeIfNull: false,
  )


  final List<String>? ids;



  @JsonKey(
    
    name: r'kind',
    required: false,
    includeIfNull: false,
  unknownEnumValue: NotificationSelectorDtoKindEnum.unknownDefaultOpenApi,
  )


  final NotificationSelectorDtoKindEnum? kind;



  @JsonKey(
    
    name: r'all',
    required: false,
    includeIfNull: false,
  )


  final bool? all;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationSelectorDto &&
      other.ids == ids &&
      other.kind == kind &&
      other.all == all;

    @override
    int get hashCode =>
        ids.hashCode +
        kind.hashCode +
        all.hashCode;

  factory NotificationSelectorDto.fromJson(Map<String, dynamic> json) => _$NotificationSelectorDtoFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSelectorDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum NotificationSelectorDtoKindEnum {
@JsonValue(r'system')
system(r'system'),
@JsonValue(r'whatsapp_message')
whatsappMessage(r'whatsapp_message'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const NotificationSelectorDtoKindEnum(this.value);

final String value;

@override
String toString() => value;
}


