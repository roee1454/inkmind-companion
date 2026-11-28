//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'project_policy_settings_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProjectPolicySettingsDtoOutput {
  /// Returns a new [ProjectPolicySettingsDtoOutput] instance.
  ProjectPolicySettingsDtoOutput({

    required  this.touchUpPolicy,

    required  this.touchUpFreeDays,

    required  this.depositApplication,

    required  this.depositPerSession,

    required  this.healingPeriodDays,

    required  this.consultationFollowupDays,

    required  this.consultationLostAfterDays,

    required  this.inquiryLostAfterDays,

    required  this.dormantAfterMonths,

    required  this.postProjectFeedback,

    required  this.easyReviewLink,
  });

  @JsonKey(
    
    name: r'touchUpPolicy',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ProjectPolicySettingsDtoOutputTouchUpPolicyEnum.unknownDefaultOpenApi,
  )


  final ProjectPolicySettingsDtoOutputTouchUpPolicyEnum? touchUpPolicy;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'touchUpFreeDays',
    required: true,
    includeIfNull: true,
  )


  final int? touchUpFreeDays;



  @JsonKey(
    
    name: r'depositApplication',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ProjectPolicySettingsDtoOutputDepositApplicationEnum.unknownDefaultOpenApi,
  )


  final ProjectPolicySettingsDtoOutputDepositApplicationEnum? depositApplication;



  @JsonKey(
    
    name: r'depositPerSession',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ProjectPolicySettingsDtoOutputDepositPerSessionEnum.unknownDefaultOpenApi,
  )


  final ProjectPolicySettingsDtoOutputDepositPerSessionEnum? depositPerSession;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'healingPeriodDays',
    required: true,
    includeIfNull: true,
  )


  final int? healingPeriodDays;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'consultationFollowupDays',
    required: true,
    includeIfNull: true,
  )


  final int? consultationFollowupDays;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'consultationLostAfterDays',
    required: true,
    includeIfNull: true,
  )


  final int? consultationLostAfterDays;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'inquiryLostAfterDays',
    required: true,
    includeIfNull: true,
  )


  final int? inquiryLostAfterDays;



          // minimum: 1
          // maximum: 120
  @JsonKey(
    
    name: r'dormantAfterMonths',
    required: true,
    includeIfNull: true,
  )


  final int? dormantAfterMonths;



  @JsonKey(
    
    name: r'postProjectFeedback',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ProjectPolicySettingsDtoOutputPostProjectFeedbackEnum.unknownDefaultOpenApi,
  )


  final ProjectPolicySettingsDtoOutputPostProjectFeedbackEnum? postProjectFeedback;



  @JsonKey(
    
    name: r'easyReviewLink',
    required: true,
    includeIfNull: true,
  )


  final String? easyReviewLink;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProjectPolicySettingsDtoOutput &&
      other.touchUpPolicy == touchUpPolicy &&
      other.touchUpFreeDays == touchUpFreeDays &&
      other.depositApplication == depositApplication &&
      other.depositPerSession == depositPerSession &&
      other.healingPeriodDays == healingPeriodDays &&
      other.consultationFollowupDays == consultationFollowupDays &&
      other.consultationLostAfterDays == consultationLostAfterDays &&
      other.inquiryLostAfterDays == inquiryLostAfterDays &&
      other.dormantAfterMonths == dormantAfterMonths &&
      other.postProjectFeedback == postProjectFeedback &&
      other.easyReviewLink == easyReviewLink;

    @override
    int get hashCode =>
        (touchUpPolicy == null ? 0 : touchUpPolicy.hashCode) +
        (touchUpFreeDays == null ? 0 : touchUpFreeDays.hashCode) +
        (depositApplication == null ? 0 : depositApplication.hashCode) +
        (depositPerSession == null ? 0 : depositPerSession.hashCode) +
        (healingPeriodDays == null ? 0 : healingPeriodDays.hashCode) +
        (consultationFollowupDays == null ? 0 : consultationFollowupDays.hashCode) +
        (consultationLostAfterDays == null ? 0 : consultationLostAfterDays.hashCode) +
        (inquiryLostAfterDays == null ? 0 : inquiryLostAfterDays.hashCode) +
        (dormantAfterMonths == null ? 0 : dormantAfterMonths.hashCode) +
        (postProjectFeedback == null ? 0 : postProjectFeedback.hashCode) +
        (easyReviewLink == null ? 0 : easyReviewLink.hashCode);

  factory ProjectPolicySettingsDtoOutput.fromJson(Map<String, dynamic> json) => _$ProjectPolicySettingsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectPolicySettingsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProjectPolicySettingsDtoOutputTouchUpPolicyEnum {
@JsonValue(r'free_within_days')
freeWithinDays(r'free_within_days'),
@JsonValue(r'charged')
charged(r'charged'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectPolicySettingsDtoOutputTouchUpPolicyEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectPolicySettingsDtoOutputDepositApplicationEnum {
@JsonValue(r'first_session')
firstSession(r'first_session'),
@JsonValue(r'last_session')
lastSession(r'last_session'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectPolicySettingsDtoOutputDepositApplicationEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectPolicySettingsDtoOutputDepositPerSessionEnum {
@JsonValue(r'required')
required_(r'required'),
@JsonValue(r'not_required')
notRequired(r'not_required'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectPolicySettingsDtoOutputDepositPerSessionEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ProjectPolicySettingsDtoOutputPostProjectFeedbackEnum {
@JsonValue(r'review_links')
reviewLinks(r'review_links'),
@JsonValue(r'nps_then_review')
npsThenReview(r'nps_then_review'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProjectPolicySettingsDtoOutputPostProjectFeedbackEnum(this.value);

final String value;

@override
String toString() => value;
}


