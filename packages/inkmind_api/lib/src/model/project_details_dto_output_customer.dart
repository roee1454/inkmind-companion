//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'project_details_dto_output_customer.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectDetailsDtoOutputCustomer {
  /// Returns a new [ProjectDetailsDtoOutputCustomer] instance.
  ProjectDetailsDtoOutputCustomer({

    required  this.id,

    required  this.name,

    required  this.phone,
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





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectDetailsDtoOutputCustomer &&
      other.id == id &&
      other.name == name &&
      other.phone == phone;

    @override
    int get hashCode =>
        id.hashCode +
        (name == null ? 0 : name.hashCode) +
        phone.hashCode;

  factory ProjectDetailsDtoOutputCustomer.fromJson(Map<String, dynamic> json) => _$ProjectDetailsDtoOutputCustomerFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectDetailsDtoOutputCustomerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

