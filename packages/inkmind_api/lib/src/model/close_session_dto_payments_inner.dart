//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'close_session_dto_payments_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CloseSessionDtoPaymentsInner {
  /// Returns a new [CloseSessionDtoPaymentsInner] instance.
  CloseSessionDtoPaymentsInner({

    required  this.method,

    required  this.amount,
  });

  @JsonKey(
    
    name: r'method',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CloseSessionDtoPaymentsInnerMethodEnum.unknownDefaultOpenApi,
  )


  final CloseSessionDtoPaymentsInnerMethodEnum method;



          // minimum: 0
          // maximum: 1000000
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CloseSessionDtoPaymentsInner &&
      other.method == method &&
      other.amount == amount;

    @override
    int get hashCode =>
        method.hashCode +
        amount.hashCode;

  factory CloseSessionDtoPaymentsInner.fromJson(Map<String, dynamic> json) => _$CloseSessionDtoPaymentsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CloseSessionDtoPaymentsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CloseSessionDtoPaymentsInnerMethodEnum {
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

const CloseSessionDtoPaymentsInnerMethodEnum(this.value);

final String value;

@override
String toString() => value;
}


