//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'customer_overview_dto_output_totals.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerOverviewDtoOutputTotals {
  /// Returns a new [CustomerOverviewDtoOutputTotals] instance.
  CustomerOverviewDtoOutputTotals({

    required  this.paid,

    required  this.due,

    required  this.credit,

    required  this.awaitingVerification,
  });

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



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'awaitingVerification',
    required: true,
    includeIfNull: false,
  )


  final int awaitingVerification;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerOverviewDtoOutputTotals &&
      other.paid == paid &&
      other.due == due &&
      other.credit == credit &&
      other.awaitingVerification == awaitingVerification;

    @override
    int get hashCode =>
        paid.hashCode +
        due.hashCode +
        credit.hashCode +
        awaitingVerification.hashCode;

  factory CustomerOverviewDtoOutputTotals.fromJson(Map<String, dynamic> json) => _$CustomerOverviewDtoOutputTotalsFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerOverviewDtoOutputTotalsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

