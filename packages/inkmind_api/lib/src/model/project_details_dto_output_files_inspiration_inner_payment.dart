//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'project_details_dto_output_files_inspiration_inner_payment.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectDetailsDtoOutputFilesInspirationInnerPayment {
  /// Returns a new [ProjectDetailsDtoOutputFilesInspirationInnerPayment] instance.
  ProjectDetailsDtoOutputFilesInspirationInnerPayment({

    required  this.kind,

    required  this.status,

    required  this.amount,
  });

  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnum.unknownDefaultOpenApi,
  )


  final ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnum kind;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum.unknownDefaultOpenApi,
  )


  final ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum status;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectDetailsDtoOutputFilesInspirationInnerPayment &&
      other.kind == kind &&
      other.status == status &&
      other.amount == amount;

    @override
    int get hashCode =>
        kind.hashCode +
        status.hashCode +
        amount.hashCode;

  factory ProjectDetailsDtoOutputFilesInspirationInnerPayment.fromJson(Map<String, dynamic> json) => _$ProjectDetailsDtoOutputFilesInspirationInnerPaymentFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectDetailsDtoOutputFilesInspirationInnerPaymentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnum {
@JsonValue(r'deposit')
deposit(r'deposit'),
@JsonValue(r'payment')
payment(r'payment'),
@JsonValue(r'refund')
refund(r'refund'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum {
@JsonValue(r'pending_verification')
pendingVerification(r'pending_verification'),
@JsonValue(r'verified')
verified(r'verified'),
@JsonValue(r'rejected')
rejected(r'rejected'),
@JsonValue(r'voided')
voided(r'voided'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


