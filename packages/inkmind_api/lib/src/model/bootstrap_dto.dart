//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bootstrap_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BootstrapDto {
  /// Returns a new [BootstrapDto] instance.
  BootstrapDto({

    required  this.name,

    required  this.email,

    required  this.phone,

    required  this.password,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'password',
    required: true,
    includeIfNull: false,
  )


  final String password;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BootstrapDto &&
      other.name == name &&
      other.email == email &&
      other.phone == phone &&
      other.password == password;

    @override
    int get hashCode =>
        name.hashCode +
        email.hashCode +
        phone.hashCode +
        password.hashCode;

  factory BootstrapDto.fromJson(Map<String, dynamic> json) => _$BootstrapDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BootstrapDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

