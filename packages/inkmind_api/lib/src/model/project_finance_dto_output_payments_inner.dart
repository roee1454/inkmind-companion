//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'project_finance_dto_output_payments_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectFinanceDtoOutputPaymentsInner {
  /// Returns a new [ProjectFinanceDtoOutputPaymentsInner] instance.
  ProjectFinanceDtoOutputPaymentsInner({

    required  this.id,

    required  this.appointmentId,

    required  this.kind,

    required  this.method,

    required  this.amount,

    required  this.status,

    required  this.receivedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: true,
  )


  final String? appointmentId;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectFinanceDtoOutputPaymentsInnerKindEnum.unknownDefaultOpenApi,
  )


  final ProjectFinanceDtoOutputPaymentsInnerKindEnum kind;



  @JsonKey(
    
    name: r'method',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectFinanceDtoOutputPaymentsInnerMethodEnum.unknownDefaultOpenApi,
  )


  final ProjectFinanceDtoOutputPaymentsInnerMethodEnum method;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectFinanceDtoOutputPaymentsInnerStatusEnum.unknownDefaultOpenApi,
  )


  final ProjectFinanceDtoOutputPaymentsInnerStatusEnum status;



  @JsonKey(
    
    name: r'receivedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? receivedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectFinanceDtoOutputPaymentsInner &&
      other.id == id &&
      other.appointmentId == appointmentId &&
      other.kind == kind &&
      other.method == method &&
      other.amount == amount &&
      other.status == status &&
      other.receivedAt == receivedAt;

    @override
    int get hashCode =>
        id.hashCode +
        (appointmentId == null ? 0 : appointmentId.hashCode) +
        kind.hashCode +
        method.hashCode +
        amount.hashCode +
        status.hashCode +
        (receivedAt == null ? 0 : receivedAt.hashCode);

  factory ProjectFinanceDtoOutputPaymentsInner.fromJson(Map<String, dynamic> json) => _$ProjectFinanceDtoOutputPaymentsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectFinanceDtoOutputPaymentsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectFinanceDtoOutputPaymentsInnerKindEnum {
@JsonValue(r'deposit')
deposit(r'deposit'),
@JsonValue(r'payment')
payment(r'payment'),
@JsonValue(r'refund')
refund(r'refund'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectFinanceDtoOutputPaymentsInnerKindEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectFinanceDtoOutputPaymentsInnerMethodEnum {
@JsonValue(r'bit')
bit(r'bit'),
@JsonValue(r'paybox')
paybox(r'paybox'),
@JsonValue(r'cash')
cash(r'cash'),
@JsonValue(r'credit_card')
creditCard(r'credit_card'),
@JsonValue(r'bank_transfer')
bankTransfer(r'bank_transfer'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectFinanceDtoOutputPaymentsInnerMethodEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectFinanceDtoOutputPaymentsInnerStatusEnum {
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

const ProjectFinanceDtoOutputPaymentsInnerStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


