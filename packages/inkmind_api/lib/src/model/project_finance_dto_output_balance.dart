//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'project_finance_dto_output_balance.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectFinanceDtoOutputBalance {
  /// Returns a new [ProjectFinanceDtoOutputBalance] instance.
  ProjectFinanceDtoOutputBalance({

    required  this.billed,

    required  this.paid,

    required  this.refunded,

    required  this.due,

    required  this.credit,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'billed',
    required: true,
    includeIfNull: false,
  )


  final int billed;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'paid',
    required: true,
    includeIfNull: false,
  )


  final int paid;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'refunded',
    required: true,
    includeIfNull: false,
  )


  final int refunded;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'due',
    required: true,
    includeIfNull: false,
  )


  final int due;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'credit',
    required: true,
    includeIfNull: false,
  )


  final int credit;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectFinanceDtoOutputBalance &&
      other.billed == billed &&
      other.paid == paid &&
      other.refunded == refunded &&
      other.due == due &&
      other.credit == credit;

    @override
    int get hashCode =>
        billed.hashCode +
        paid.hashCode +
        refunded.hashCode +
        due.hashCode +
        credit.hashCode;

  factory ProjectFinanceDtoOutputBalance.fromJson(Map<String, dynamic> json) => _$ProjectFinanceDtoOutputBalanceFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectFinanceDtoOutputBalanceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

