//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'customer_overview_dto_output_payments_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerOverviewDtoOutputPaymentsInner {
  /// Returns a new [CustomerOverviewDtoOutputPaymentsInner] instance.
  CustomerOverviewDtoOutputPaymentsInner({

    required  this.id,

    required  this.appointmentId,

    required  this.kind,

    required  this.method,

    required  this.amount,

    required  this.status,

    required  this.receivedAt,

    required  this.createdAt,

    required  this.projectId,

    required  this.projectTitle,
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
  unknownEnumValue: CustomerOverviewDtoOutputPaymentsInnerKindEnum.unknownDefaultOpenApi,
  )


  final CustomerOverviewDtoOutputPaymentsInnerKindEnum kind;



  @JsonKey(
    
    name: r'method',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerOverviewDtoOutputPaymentsInnerMethodEnum.unknownDefaultOpenApi,
  )


  final CustomerOverviewDtoOutputPaymentsInnerMethodEnum method;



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
  unknownEnumValue: CustomerOverviewDtoOutputPaymentsInnerStatusEnum.unknownDefaultOpenApi,
  )


  final CustomerOverviewDtoOutputPaymentsInnerStatusEnum status;



  @JsonKey(
    
    name: r'receivedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? receivedAt;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'projectId',
    required: true,
    includeIfNull: false,
  )


  final String projectId;



  @JsonKey(
    
    name: r'projectTitle',
    required: true,
    includeIfNull: false,
  )


  final String projectTitle;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerOverviewDtoOutputPaymentsInner &&
      other.id == id &&
      other.appointmentId == appointmentId &&
      other.kind == kind &&
      other.method == method &&
      other.amount == amount &&
      other.status == status &&
      other.receivedAt == receivedAt &&
      other.createdAt == createdAt &&
      other.projectId == projectId &&
      other.projectTitle == projectTitle;

    @override
    int get hashCode =>
        id.hashCode +
        (appointmentId == null ? 0 : appointmentId.hashCode) +
        kind.hashCode +
        method.hashCode +
        amount.hashCode +
        status.hashCode +
        (receivedAt == null ? 0 : receivedAt.hashCode) +
        createdAt.hashCode +
        projectId.hashCode +
        projectTitle.hashCode;

  factory CustomerOverviewDtoOutputPaymentsInner.fromJson(Map<String, dynamic> json) => _$CustomerOverviewDtoOutputPaymentsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerOverviewDtoOutputPaymentsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CustomerOverviewDtoOutputPaymentsInnerKindEnum {
@JsonValue(r'deposit')
deposit(r'deposit'),
@JsonValue(r'payment')
payment(r'payment'),
@JsonValue(r'refund')
refund(r'refund'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CustomerOverviewDtoOutputPaymentsInnerKindEnum(this.value);

final String value;

@override
String toString() => value;
}



enum CustomerOverviewDtoOutputPaymentsInnerMethodEnum {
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

const CustomerOverviewDtoOutputPaymentsInnerMethodEnum(this.value);

final String value;

@override
String toString() => value;
}



enum CustomerOverviewDtoOutputPaymentsInnerStatusEnum {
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

const CustomerOverviewDtoOutputPaymentsInnerStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


