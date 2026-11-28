//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_project_policy_settings_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateProjectPolicySettingsDto {
  /// Returns a new [UpdateProjectPolicySettingsDto] instance.
  UpdateProjectPolicySettingsDto({

     this.touchUpPolicy,

     this.touchUpFreeDays,

     this.depositApplication,

     this.depositPerSession,

     this.healingPeriodDays,

     this.consultationFollowupDays,

     this.consultationLostAfterDays,

     this.inquiryLostAfterDays,

     this.dormantAfterMonths,

     this.postProjectFeedback,

     this.easyReviewLink,
  });

  @JsonKey(
    
    name: r'touchUpPolicy',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateProjectPolicySettingsDtoTouchUpPolicyEnum.unknownDefaultOpenApi,
  )


  final UpdateProjectPolicySettingsDtoTouchUpPolicyEnum? touchUpPolicy;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'touchUpFreeDays',
    required: false,
    includeIfNull: false,
  )


  final int? touchUpFreeDays;



  @JsonKey(
    
    name: r'depositApplication',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateProjectPolicySettingsDtoDepositApplicationEnum.unknownDefaultOpenApi,
  )


  final UpdateProjectPolicySettingsDtoDepositApplicationEnum? depositApplication;



  @JsonKey(
    
    name: r'depositPerSession',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateProjectPolicySettingsDtoDepositPerSessionEnum.unknownDefaultOpenApi,
  )


  final UpdateProjectPolicySettingsDtoDepositPerSessionEnum? depositPerSession;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'healingPeriodDays',
    required: false,
    includeIfNull: false,
  )


  final int? healingPeriodDays;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'consultationFollowupDays',
    required: false,
    includeIfNull: false,
  )


  final int? consultationFollowupDays;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'consultationLostAfterDays',
    required: false,
    includeIfNull: false,
  )


  final int? consultationLostAfterDays;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'inquiryLostAfterDays',
    required: false,
    includeIfNull: false,
  )


  final int? inquiryLostAfterDays;



          // minimum: 1
          // maximum: 120
  @JsonKey(
    
    name: r'dormantAfterMonths',
    required: false,
    includeIfNull: false,
  )


  final int? dormantAfterMonths;



  @JsonKey(
    
    name: r'postProjectFeedback',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateProjectPolicySettingsDtoPostProjectFeedbackEnum.unknownDefaultOpenApi,
  )


  final UpdateProjectPolicySettingsDtoPostProjectFeedbackEnum? postProjectFeedback;



  @JsonKey(
    
    name: r'easyReviewLink',
    required: false,
    includeIfNull: false,
  )


  final String? easyReviewLink;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateProjectPolicySettingsDto &&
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

  factory UpdateProjectPolicySettingsDto.fromJson(Map<String, dynamic> json) => _$UpdateProjectPolicySettingsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProjectPolicySettingsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum UpdateProjectPolicySettingsDtoTouchUpPolicyEnum {
@JsonValue(r'free_within_days')
freeWithinDays(r'free_within_days'),
@JsonValue(r'charged')
charged(r'charged'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UpdateProjectPolicySettingsDtoTouchUpPolicyEnum(this.value);

final String value;

@override
String toString() => value;
}



enum UpdateProjectPolicySettingsDtoDepositApplicationEnum {
@JsonValue(r'first_session')
firstSession(r'first_session'),
@JsonValue(r'last_session')
lastSession(r'last_session'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UpdateProjectPolicySettingsDtoDepositApplicationEnum(this.value);

final String value;

@override
String toString() => value;
}



enum UpdateProjectPolicySettingsDtoDepositPerSessionEnum {
@JsonValue(r'required')
required_(r'required'),
@JsonValue(r'not_required')
notRequired(r'not_required'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UpdateProjectPolicySettingsDtoDepositPerSessionEnum(this.value);

final String value;

@override
String toString() => value;
}



enum UpdateProjectPolicySettingsDtoPostProjectFeedbackEnum {
@JsonValue(r'review_links')
reviewLinks(r'review_links'),
@JsonValue(r'nps_then_review')
npsThenReview(r'nps_then_review'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UpdateProjectPolicySettingsDtoPostProjectFeedbackEnum(this.value);

final String value;

@override
String toString() => value;
}


