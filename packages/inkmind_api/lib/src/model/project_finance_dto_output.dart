//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/project_finance_dto_output_appointments_inner.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output_payments_inner.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output_balance.dart';
import 'package:json_annotation/json_annotation.dart';

part 'project_finance_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectFinanceDtoOutput {
  /// Returns a new [ProjectFinanceDtoOutput] instance.
  ProjectFinanceDtoOutput({

    required  this.projectId,

    required  this.title,

    required  this.appointments,

    required  this.payments,

    required  this.balance,

    required  this.quoteMin,

    required  this.quoteMax,

    required  this.estimatedSessions,

    required  this.depositApplication,
  });

  @JsonKey(
    
    name: r'projectId',
    required: true,
    includeIfNull: false,
  )


  final String projectId;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'appointments',
    required: true,
    includeIfNull: false,
  )


  final List<ProjectFinanceDtoOutputAppointmentsInner> appointments;



  @JsonKey(
    
    name: r'payments',
    required: true,
    includeIfNull: false,
  )


  final List<ProjectFinanceDtoOutputPaymentsInner> payments;



  @JsonKey(
    
    name: r'balance',
    required: true,
    includeIfNull: false,
  )


  final ProjectFinanceDtoOutputBalance balance;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'quoteMin',
    required: true,
    includeIfNull: true,
  )


  final int? quoteMin;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'quoteMax',
    required: true,
    includeIfNull: true,
  )


  final int? quoteMax;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'estimatedSessions',
    required: true,
    includeIfNull: true,
  )


  final int? estimatedSessions;



  @JsonKey(
    
    name: r'depositApplication',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProjectFinanceDtoOutputDepositApplicationEnum.unknownDefaultOpenApi,
  )


  final ProjectFinanceDtoOutputDepositApplicationEnum depositApplication;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectFinanceDtoOutput &&
      other.projectId == projectId &&
      other.title == title &&
      other.appointments == appointments &&
      other.payments == payments &&
      other.balance == balance &&
      other.quoteMin == quoteMin &&
      other.quoteMax == quoteMax &&
      other.estimatedSessions == estimatedSessions &&
      other.depositApplication == depositApplication;

    @override
    int get hashCode =>
        projectId.hashCode +
        title.hashCode +
        appointments.hashCode +
        payments.hashCode +
        balance.hashCode +
        (quoteMin == null ? 0 : quoteMin.hashCode) +
        (quoteMax == null ? 0 : quoteMax.hashCode) +
        (estimatedSessions == null ? 0 : estimatedSessions.hashCode) +
        depositApplication.hashCode;

  factory ProjectFinanceDtoOutput.fromJson(Map<String, dynamic> json) => _$ProjectFinanceDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectFinanceDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectFinanceDtoOutputDepositApplicationEnum {
@JsonValue(r'first_session')
firstSession(r'first_session'),
@JsonValue(r'last_session')
lastSession(r'last_session'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectFinanceDtoOutputDepositApplicationEnum(this.value);

final String value;

@override
String toString() => value;
}


