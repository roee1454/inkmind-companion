//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/customer_dto_output_blacklist.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_list_dto_output_items_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerListDtoOutputItemsInner {
  /// Returns a new [CustomerListDtoOutputItemsInner] instance.
  CustomerListDtoOutputItemsInner({

    required  this.id,

    required  this.name,

    required  this.phone,

    required  this.email,

    required  this.source_,

    required  this.isVip,

    required  this.chatId,

    required  this.createdAt,

    required  this.updatedAt,

    required  this.lifecycle,

    required  this.healthDeclarationSigned,

    required  this.healthDeclarationDate,

    required  this.healthDeclarationUrl,

    required  this.allergies,

    required  this.medicalNotes,

    required  this.healthDeclarationAnswers,

    required  this.blacklist,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: true,
  )


  final String? email;



  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: true,
  )


  final String? source_;



  @JsonKey(
    
    name: r'isVip',
    required: true,
    includeIfNull: false,
  )


  final bool isVip;



  @JsonKey(
    
    name: r'chatId',
    required: true,
    includeIfNull: true,
  )


  final String? chatId;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'updatedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime updatedAt;



  @JsonKey(
    
    name: r'lifecycle',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerListDtoOutputItemsInnerLifecycleEnum.unknownDefaultOpenApi,
  )


  final CustomerListDtoOutputItemsInnerLifecycleEnum lifecycle;



  @JsonKey(
    
    name: r'healthDeclarationSigned',
    required: true,
    includeIfNull: false,
  )


  final bool healthDeclarationSigned;



  @JsonKey(
    
    name: r'healthDeclarationDate',
    required: true,
    includeIfNull: true,
  )


  final DateTime? healthDeclarationDate;



  @JsonKey(
    
    name: r'healthDeclarationUrl',
    required: true,
    includeIfNull: true,
  )


  final String? healthDeclarationUrl;



  @JsonKey(
    
    name: r'allergies',
    required: true,
    includeIfNull: true,
  )


  final String? allergies;



  @JsonKey(
    
    name: r'medicalNotes',
    required: true,
    includeIfNull: true,
  )


  final String? medicalNotes;



  @JsonKey(
    
    name: r'healthDeclarationAnswers',
    required: true,
    includeIfNull: true,
  )


  final Map<String, Object>? healthDeclarationAnswers;



  @JsonKey(
    
    name: r'blacklist',
    required: true,
    includeIfNull: true,
  )


  final CustomerDtoOutputBlacklist? blacklist;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerListDtoOutputItemsInner &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.email == email &&
      other.source_ == source_ &&
      other.isVip == isVip &&
      other.chatId == chatId &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.lifecycle == lifecycle &&
      other.healthDeclarationSigned == healthDeclarationSigned &&
      other.healthDeclarationDate == healthDeclarationDate &&
      other.healthDeclarationUrl == healthDeclarationUrl &&
      other.allergies == allergies &&
      other.medicalNotes == medicalNotes &&
      other.healthDeclarationAnswers == healthDeclarationAnswers &&
      other.blacklist == blacklist;

    @override
    int get hashCode =>
        id.hashCode +
        (name == null ? 0 : name.hashCode) +
        phone.hashCode +
        (email == null ? 0 : email.hashCode) +
        (source_ == null ? 0 : source_.hashCode) +
        isVip.hashCode +
        (chatId == null ? 0 : chatId.hashCode) +
        createdAt.hashCode +
        updatedAt.hashCode +
        lifecycle.hashCode +
        healthDeclarationSigned.hashCode +
        (healthDeclarationDate == null ? 0 : healthDeclarationDate.hashCode) +
        (healthDeclarationUrl == null ? 0 : healthDeclarationUrl.hashCode) +
        (allergies == null ? 0 : allergies.hashCode) +
        (medicalNotes == null ? 0 : medicalNotes.hashCode) +
        (healthDeclarationAnswers == null ? 0 : healthDeclarationAnswers.hashCode) +
        (blacklist == null ? 0 : blacklist.hashCode);

  factory CustomerListDtoOutputItemsInner.fromJson(Map<String, dynamic> json) => _$CustomerListDtoOutputItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerListDtoOutputItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CustomerListDtoOutputItemsInnerLifecycleEnum {
@JsonValue(r'lead')
lead(r'lead'),
@JsonValue(r'prospect')
prospect(r'prospect'),
@JsonValue(r'client')
client(r'client'),
@JsonValue(r'returning')
returning(r'returning'),
@JsonValue(r'dormant')
dormant(r'dormant'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CustomerListDtoOutputItemsInnerLifecycleEnum(this.value);

final String value;

@override
String toString() => value;
}


