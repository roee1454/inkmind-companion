//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/active_project_result_dto_output_active_project.dart';
import 'package:inkmind_api/src/model/customer_overview_dto_output_payments_inner.dart';
import 'package:inkmind_api/src/model/customer_overview_dto_output_totals.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_overview_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerOverviewDtoOutput {
  /// Returns a new [CustomerOverviewDtoOutput] instance.
  CustomerOverviewDtoOutput({

    required  this.conversationId,

    required  this.projects,

    required  this.payments,

    required  this.totals,
  });

  @JsonKey(
    
    name: r'conversationId',
    required: true,
    includeIfNull: true,
  )


  final String? conversationId;



  @JsonKey(
    
    name: r'projects',
    required: true,
    includeIfNull: false,
  )


  final List<ActiveProjectResultDtoOutputActiveProject> projects;



  @JsonKey(
    
    name: r'payments',
    required: true,
    includeIfNull: false,
  )


  final List<CustomerOverviewDtoOutputPaymentsInner> payments;



  @JsonKey(
    
    name: r'totals',
    required: true,
    includeIfNull: false,
  )


  final CustomerOverviewDtoOutputTotals totals;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerOverviewDtoOutput &&
      other.conversationId == conversationId &&
      other.projects == projects &&
      other.payments == payments &&
      other.totals == totals;

    @override
    int get hashCode =>
        (conversationId == null ? 0 : conversationId.hashCode) +
        projects.hashCode +
        payments.hashCode +
        totals.hashCode;

  factory CustomerOverviewDtoOutput.fromJson(Map<String, dynamic> json) => _$CustomerOverviewDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerOverviewDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

