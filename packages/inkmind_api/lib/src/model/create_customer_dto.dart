//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'create_customer_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateCustomerDto {
  /// Returns a new [CreateCustomerDto] instance.
  CreateCustomerDto({

    required  this.phone,

     this.name,

     this.email,

     this.source_,

     this.isVip,

     this.healthDeclarationSigned,

     this.healthDeclarationDate,

     this.healthDeclarationUrl,

     this.allergies,

     this.medicalNotes,

     this.healthDeclarationAnswers,
  });

  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



  @JsonKey(
    
    name: r'email',
    required: false,
    includeIfNull: false,
  )


  final String? email;



  @JsonKey(
    
    name: r'source',
    required: false,
    includeIfNull: false,
  )


  final String? source_;



  @JsonKey(
    
    name: r'isVip',
    required: false,
    includeIfNull: false,
  )


  final bool? isVip;



  @JsonKey(
    
    name: r'healthDeclarationSigned',
    required: false,
    includeIfNull: false,
  )


  final bool? healthDeclarationSigned;



  @JsonKey(
    
    name: r'healthDeclarationDate',
    required: false,
    includeIfNull: false,
  )


  final DateTime? healthDeclarationDate;



  @JsonKey(
    
    name: r'healthDeclarationUrl',
    required: false,
    includeIfNull: false,
  )


  final String? healthDeclarationUrl;



  @JsonKey(
    
    name: r'allergies',
    required: false,
    includeIfNull: false,
  )


  final String? allergies;



  @JsonKey(
    
    name: r'medicalNotes',
    required: false,
    includeIfNull: false,
  )


  final String? medicalNotes;



  @JsonKey(
    
    name: r'healthDeclarationAnswers',
    required: false,
    includeIfNull: false,
  )


  final Map<String, Object>? healthDeclarationAnswers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateCustomerDto &&
      other.phone == phone &&
      other.name == name &&
      other.email == email &&
      other.source_ == source_ &&
      other.isVip == isVip &&
      other.healthDeclarationSigned == healthDeclarationSigned &&
      other.healthDeclarationDate == healthDeclarationDate &&
      other.healthDeclarationUrl == healthDeclarationUrl &&
      other.allergies == allergies &&
      other.medicalNotes == medicalNotes &&
      other.healthDeclarationAnswers == healthDeclarationAnswers;

    @override
    int get hashCode =>
        phone.hashCode +
        (name == null ? 0 : name.hashCode) +
        (email == null ? 0 : email.hashCode) +
        (source_ == null ? 0 : source_.hashCode) +
        isVip.hashCode +
        healthDeclarationSigned.hashCode +
        (healthDeclarationDate == null ? 0 : healthDeclarationDate.hashCode) +
        (healthDeclarationUrl == null ? 0 : healthDeclarationUrl.hashCode) +
        (allergies == null ? 0 : allergies.hashCode) +
        (medicalNotes == null ? 0 : medicalNotes.hashCode) +
        (healthDeclarationAnswers == null ? 0 : healthDeclarationAnswers.hashCode);

  factory CreateCustomerDto.fromJson(Map<String, dynamic> json) => _$CreateCustomerDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCustomerDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

