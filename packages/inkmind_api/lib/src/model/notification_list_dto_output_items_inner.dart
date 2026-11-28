//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'notification_list_dto_output_items_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationListDtoOutputItemsInner {
  /// Returns a new [NotificationListDtoOutputItemsInner] instance.
  NotificationListDtoOutputItemsInner({

    required  this.id,

    required  this.title,

    required  this.message,

    required  this.type,

    required  this.kind,

    required  this.read,

    required  this.link,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  unknownEnumValue: NotificationListDtoOutputItemsInnerTypeEnum.unknownDefaultOpenApi,
  )


  final NotificationListDtoOutputItemsInnerTypeEnum type;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: NotificationListDtoOutputItemsInnerKindEnum.unknownDefaultOpenApi,
  )


  final NotificationListDtoOutputItemsInnerKindEnum kind;



  @JsonKey(
    
    name: r'read',
    required: true,
    includeIfNull: false,
  )


  final bool read;



  @JsonKey(
    
    name: r'link',
    required: true,
    includeIfNull: true,
  )


  final String? link;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationListDtoOutputItemsInner &&
      other.id == id &&
      other.title == title &&
      other.message == message &&
      other.type == type &&
      other.kind == kind &&
      other.read == read &&
      other.link == link &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        title.hashCode +
        message.hashCode +
        type.hashCode +
        kind.hashCode +
        read.hashCode +
        (link == null ? 0 : link.hashCode) +
        createdAt.hashCode;

  factory NotificationListDtoOutputItemsInner.fromJson(Map<String, dynamic> json) => _$NotificationListDtoOutputItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationListDtoOutputItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum NotificationListDtoOutputItemsInnerTypeEnum {
@JsonValue(r'info')
info(r'info'),
@JsonValue(r'warning')
warning(r'warning'),
@JsonValue(r'error')
error(r'error'),
@JsonValue(r'success')
success(r'success'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const NotificationListDtoOutputItemsInnerTypeEnum(this.value);

final String value;

@override
String toString() => value;
}



enum NotificationListDtoOutputItemsInnerKindEnum {
@JsonValue(r'system')
system(r'system'),
@JsonValue(r'whatsapp_message')
whatsappMessage(r'whatsapp_message'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const NotificationListDtoOutputItemsInnerKindEnum(this.value);

final String value;

@override
String toString() => value;
}


