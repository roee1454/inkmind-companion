//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/appointment_dto_output_project_position.dart';
import 'package:inkmind_api/src/model/appointment_dto_output_project_balance.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_moved_to_artist_dto_output_appointment.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentMovedToArtistDtoOutputAppointment {
  /// Returns a new [AppointmentMovedToArtistDtoOutputAppointment] instance.
  AppointmentMovedToArtistDtoOutputAppointment({

    required  this.id,

    required  this.projectId,

    required  this.kind,

    required  this.projectPosition,

    required  this.projectBalance,

    required  this.customerId,

    required  this.chatId,

    required  this.staffId,

    required  this.startTime,

    required  this.durationMinutes,

    required  this.status,

    required  this.createdAt,

    required  this.leadName,

    required  this.participant,

    required  this.leadPhone,

    required  this.staffName,

    required  this.style,

    required  this.priceMin,

    required  this.priceMax,

    required  this.finalPrice,

    required  this.chargeWaived,

    required  this.depositAmount,

    required  this.hasDeposit,

    required  this.slotConfirmed,

    required  this.notes,

    required  this.isException,

    required  this.source_,

    required  this.referenceImages,

    required  this.paymentReceiptUrl,

    required  this.healthDeclarationSigned,

    required  this.healthDeclarationDate,

    required  this.healthDeclarationFileUrl,

    required  this.medicalNotes,

    required  this.healthDeclarationAnswers,

    required  this.allergies,

    required  this.googleSyncStatus,

    required  this.googleEventId,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'projectId',
    required: true,
    includeIfNull: false,
  )


  final String projectId;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AppointmentMovedToArtistDtoOutputAppointmentKindEnum.unknownDefaultOpenApi,
  )


  final AppointmentMovedToArtistDtoOutputAppointmentKindEnum kind;



  @JsonKey(
    
    name: r'projectPosition',
    required: true,
    includeIfNull: true,
  )


  final AppointmentDtoOutputProjectPosition? projectPosition;



  @JsonKey(
    
    name: r'projectBalance',
    required: true,
    includeIfNull: true,
  )


  final AppointmentDtoOutputProjectBalance? projectBalance;



  @JsonKey(
    
    name: r'customerId',
    required: true,
    includeIfNull: false,
  )


  final String customerId;



  @JsonKey(
    
    name: r'chatId',
    required: true,
    includeIfNull: true,
  )


  final String? chatId;



  @JsonKey(
    
    name: r'staffId',
    required: true,
    includeIfNull: true,
  )


  final String? staffId;



  @JsonKey(
    
    name: r'startTime',
    required: true,
    includeIfNull: false,
  )


  final DateTime startTime;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'durationMinutes',
    required: true,
    includeIfNull: false,
  )


  final int durationMinutes;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AppointmentMovedToArtistDtoOutputAppointmentStatusEnum.unknownDefaultOpenApi,
  )


  final AppointmentMovedToArtistDtoOutputAppointmentStatusEnum status;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'leadName',
    required: true,
    includeIfNull: true,
  )


  final String? leadName;



  @JsonKey(
    
    name: r'participant',
    required: true,
    includeIfNull: true,
  )


  final String? participant;



  @JsonKey(
    
    name: r'leadPhone',
    required: true,
    includeIfNull: true,
  )


  final String? leadPhone;



  @JsonKey(
    
    name: r'staffName',
    required: true,
    includeIfNull: true,
  )


  final String? staffName;



  @JsonKey(
    
    name: r'style',
    required: true,
    includeIfNull: true,
  )


  final String? style;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMin',
    required: true,
    includeIfNull: true,
  )


  final int? priceMin;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMax',
    required: true,
    includeIfNull: true,
  )


  final int? priceMax;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'finalPrice',
    required: true,
    includeIfNull: true,
  )


  final int? finalPrice;



  @JsonKey(
    
    name: r'chargeWaived',
    required: true,
    includeIfNull: false,
  )


  final bool chargeWaived;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'depositAmount',
    required: true,
    includeIfNull: true,
  )


  final int? depositAmount;



  @JsonKey(
    
    name: r'hasDeposit',
    required: true,
    includeIfNull: false,
  )


  final bool hasDeposit;



  @JsonKey(
    
    name: r'slotConfirmed',
    required: true,
    includeIfNull: false,
  )


  final bool slotConfirmed;



  @JsonKey(
    
    name: r'notes',
    required: true,
    includeIfNull: true,
  )


  final String? notes;



  @JsonKey(
    
    name: r'isException',
    required: true,
    includeIfNull: false,
  )


  final bool isException;



  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: true,
  unknownEnumValue: AppointmentMovedToArtistDtoOutputAppointmentSource_Enum.unknownDefaultOpenApi,
  )


  final AppointmentMovedToArtistDtoOutputAppointmentSource_Enum? source_;



  @JsonKey(
    
    name: r'referenceImages',
    required: true,
    includeIfNull: false,
  )


  final List<String> referenceImages;



  @JsonKey(
    
    name: r'paymentReceiptUrl',
    required: true,
    includeIfNull: true,
  )


  final String? paymentReceiptUrl;



  @JsonKey(
    
    name: r'healthDeclarationSigned',
    required: true,
    includeIfNull: false,
  )


  final bool healthDeclarationSigned;



  @JsonKey(
    
    name: r'healthDeclarationDate',
    required: true,
    includeIfNull: true,
  )


  final DateTime? healthDeclarationDate;



  @JsonKey(
    
    name: r'healthDeclarationFileUrl',
    required: true,
    includeIfNull: true,
  )


  final String? healthDeclarationFileUrl;



  @JsonKey(
    
    name: r'medicalNotes',
    required: true,
    includeIfNull: true,
  )


  final String? medicalNotes;



  @JsonKey(
    
    name: r'healthDeclarationAnswers',
    required: true,
    includeIfNull: true,
  )


  final Map<String, Object>? healthDeclarationAnswers;



  @JsonKey(
    
    name: r'allergies',
    required: true,
    includeIfNull: true,
  )


  final String? allergies;



  @JsonKey(
    
    name: r'googleSyncStatus',
    required: true,
    includeIfNull: true,
  unknownEnumValue: AppointmentMovedToArtistDtoOutputAppointmentGoogleSyncStatusEnum.unknownDefaultOpenApi,
  )


  final AppointmentMovedToArtistDtoOutputAppointmentGoogleSyncStatusEnum? googleSyncStatus;



  @JsonKey(
    
    name: r'googleEventId',
    required: true,
    includeIfNull: true,
  )


  final String? googleEventId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentMovedToArtistDtoOutputAppointment &&
      other.id == id &&
      other.projectId == projectId &&
      other.kind == kind &&
      other.projectPosition == projectPosition &&
      other.projectBalance == projectBalance &&
      other.customerId == customerId &&
      other.chatId == chatId &&
      other.staffId == staffId &&
      other.startTime == startTime &&
      other.durationMinutes == durationMinutes &&
      other.status == status &&
      other.createdAt == createdAt &&
      other.leadName == leadName &&
      other.participant == participant &&
      other.leadPhone == leadPhone &&
      other.staffName == staffName &&
      other.style == style &&
      other.priceMin == priceMin &&
      other.priceMax == priceMax &&
      other.finalPrice == finalPrice &&
      other.chargeWaived == chargeWaived &&
      other.depositAmount == depositAmount &&
      other.hasDeposit == hasDeposit &&
      other.slotConfirmed == slotConfirmed &&
      other.notes == notes &&
      other.isException == isException &&
      other.source_ == source_ &&
      other.referenceImages == referenceImages &&
      other.paymentReceiptUrl == paymentReceiptUrl &&
      other.healthDeclarationSigned == healthDeclarationSigned &&
      other.healthDeclarationDate == healthDeclarationDate &&
      other.healthDeclarationFileUrl == healthDeclarationFileUrl &&
      other.medicalNotes == medicalNotes &&
      other.healthDeclarationAnswers == healthDeclarationAnswers &&
      other.allergies == allergies &&
      other.googleSyncStatus == googleSyncStatus &&
      other.googleEventId == googleEventId;

    @override
    int get hashCode =>
        id.hashCode +
        projectId.hashCode +
        kind.hashCode +
        (projectPosition == null ? 0 : projectPosition.hashCode) +
        (projectBalance == null ? 0 : projectBalance.hashCode) +
        customerId.hashCode +
        (chatId == null ? 0 : chatId.hashCode) +
        (staffId == null ? 0 : staffId.hashCode) +
        startTime.hashCode +
        durationMinutes.hashCode +
        status.hashCode +
        createdAt.hashCode +
        (leadName == null ? 0 : leadName.hashCode) +
        (participant == null ? 0 : participant.hashCode) +
        (leadPhone == null ? 0 : leadPhone.hashCode) +
        (staffName == null ? 0 : staffName.hashCode) +
        (style == null ? 0 : style.hashCode) +
        (priceMin == null ? 0 : priceMin.hashCode) +
        (priceMax == null ? 0 : priceMax.hashCode) +
        (finalPrice == null ? 0 : finalPrice.hashCode) +
        chargeWaived.hashCode +
        (depositAmount == null ? 0 : depositAmount.hashCode) +
        hasDeposit.hashCode +
        slotConfirmed.hashCode +
        (notes == null ? 0 : notes.hashCode) +
        isException.hashCode +
        (source_ == null ? 0 : source_.hashCode) +
        referenceImages.hashCode +
        (paymentReceiptUrl == null ? 0 : paymentReceiptUrl.hashCode) +
        healthDeclarationSigned.hashCode +
        (healthDeclarationDate == null ? 0 : healthDeclarationDate.hashCode) +
        (healthDeclarationFileUrl == null ? 0 : healthDeclarationFileUrl.hashCode) +
        (medicalNotes == null ? 0 : medicalNotes.hashCode) +
        (healthDeclarationAnswers == null ? 0 : healthDeclarationAnswers.hashCode) +
        (allergies == null ? 0 : allergies.hashCode) +
        (googleSyncStatus == null ? 0 : googleSyncStatus.hashCode) +
        (googleEventId == null ? 0 : googleEventId.hashCode);

  factory AppointmentMovedToArtistDtoOutputAppointment.fromJson(Map<String, dynamic> json) => _$AppointmentMovedToArtistDtoOutputAppointmentFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentMovedToArtistDtoOutputAppointmentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum AppointmentMovedToArtistDtoOutputAppointmentKindEnum {
@JsonValue(r'consultation')
consultation(r'consultation'),
@JsonValue(r'session')
session(r'session'),
@JsonValue(r'touch_up')
touchUp(r'touch_up'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AppointmentMovedToArtistDtoOutputAppointmentKindEnum(this.value);

final String value;

@override
String toString() => value;
}



enum AppointmentMovedToArtistDtoOutputAppointmentStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'confirmed')
confirmed(r'confirmed'),
@JsonValue(r'cancelled')
cancelled(r'cancelled'),
@JsonValue(r'completed')
completed(r'completed'),
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AppointmentMovedToArtistDtoOutputAppointmentStatusEnum(this.value);

final String value;

@override
String toString() => value;
}



enum AppointmentMovedToArtistDtoOutputAppointmentSource_Enum {
@JsonValue(r'ai_bot')
aiBot(r'ai_bot'),
@JsonValue(r'staff_manual')
staffManual(r'staff_manual'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AppointmentMovedToArtistDtoOutputAppointmentSource_Enum(this.value);

final String value;

@override
String toString() => value;
}



enum AppointmentMovedToArtistDtoOutputAppointmentGoogleSyncStatusEnum {
@JsonValue(r'synced')
synced(r'synced'),
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'push_failed')
pushFailed(r'push_failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AppointmentMovedToArtistDtoOutputAppointmentGoogleSyncStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


