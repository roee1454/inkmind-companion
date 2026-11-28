//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'appointment_summary_result_dto_output_summary.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentSummaryResultDtoOutputSummary {
  /// Returns a new [AppointmentSummaryResultDtoOutputSummary] instance.
  AppointmentSummaryResultDtoOutputSummary({

    required  this.id,

    required  this.status,

    required  this.type,

    required  this.tattooDescription,

    required  this.staffName,

    required  this.date,

    required  this.timeSlot,

    required  this.durationMinutes,

    required  this.priceMinIls,

    required  this.priceMaxIls,

    required  this.depositAmount,

    required  this.depositPaid,

    required  this.slotConfirmed,

    required  this.healthDeclarationSigned,

    required  this.healthDeclarationDate,

    required  this.healthDeclarationFileUrl,

    required  this.medicalNotes,

    required  this.healthDeclarationAnswers,

    required  this.allergies,

    required  this.paymentReceiptUrl,

    required  this.referenceImages,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final String status;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AppointmentSummaryResultDtoOutputSummaryTypeEnum.unknownDefaultOpenApi,
  )


  final AppointmentSummaryResultDtoOutputSummaryTypeEnum type;



  @JsonKey(
    
    name: r'tattooDescription',
    required: true,
    includeIfNull: false,
  )


  final String tattooDescription;



  @JsonKey(
    
    name: r'staffName',
    required: true,
    includeIfNull: true,
  )


  final String? staffName;



  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



  @JsonKey(
    
    name: r'timeSlot',
    required: true,
    includeIfNull: false,
  )


  final String timeSlot;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'durationMinutes',
    required: true,
    includeIfNull: false,
  )


  final int durationMinutes;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMinIls',
    required: true,
    includeIfNull: true,
  )


  final int? priceMinIls;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMaxIls',
    required: true,
    includeIfNull: true,
  )


  final int? priceMaxIls;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'depositAmount',
    required: true,
    includeIfNull: true,
  )


  final int? depositAmount;



  @JsonKey(
    
    name: r'depositPaid',
    required: true,
    includeIfNull: false,
  )


  final bool depositPaid;



  @JsonKey(
    
    name: r'slotConfirmed',
    required: true,
    includeIfNull: false,
  )


  final bool slotConfirmed;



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
    
    name: r'paymentReceiptUrl',
    required: true,
    includeIfNull: true,
  )


  final String? paymentReceiptUrl;



  @JsonKey(
    
    name: r'referenceImages',
    required: true,
    includeIfNull: false,
  )


  final List<String> referenceImages;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentSummaryResultDtoOutputSummary &&
      other.id == id &&
      other.status == status &&
      other.type == type &&
      other.tattooDescription == tattooDescription &&
      other.staffName == staffName &&
      other.date == date &&
      other.timeSlot == timeSlot &&
      other.durationMinutes == durationMinutes &&
      other.priceMinIls == priceMinIls &&
      other.priceMaxIls == priceMaxIls &&
      other.depositAmount == depositAmount &&
      other.depositPaid == depositPaid &&
      other.slotConfirmed == slotConfirmed &&
      other.healthDeclarationSigned == healthDeclarationSigned &&
      other.healthDeclarationDate == healthDeclarationDate &&
      other.healthDeclarationFileUrl == healthDeclarationFileUrl &&
      other.medicalNotes == medicalNotes &&
      other.healthDeclarationAnswers == healthDeclarationAnswers &&
      other.allergies == allergies &&
      other.paymentReceiptUrl == paymentReceiptUrl &&
      other.referenceImages == referenceImages &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        status.hashCode +
        type.hashCode +
        tattooDescription.hashCode +
        (staffName == null ? 0 : staffName.hashCode) +
        date.hashCode +
        timeSlot.hashCode +
        durationMinutes.hashCode +
        (priceMinIls == null ? 0 : priceMinIls.hashCode) +
        (priceMaxIls == null ? 0 : priceMaxIls.hashCode) +
        (depositAmount == null ? 0 : depositAmount.hashCode) +
        depositPaid.hashCode +
        slotConfirmed.hashCode +
        healthDeclarationSigned.hashCode +
        (healthDeclarationDate == null ? 0 : healthDeclarationDate.hashCode) +
        (healthDeclarationFileUrl == null ? 0 : healthDeclarationFileUrl.hashCode) +
        (medicalNotes == null ? 0 : medicalNotes.hashCode) +
        (healthDeclarationAnswers == null ? 0 : healthDeclarationAnswers.hashCode) +
        (allergies == null ? 0 : allergies.hashCode) +
        (paymentReceiptUrl == null ? 0 : paymentReceiptUrl.hashCode) +
        referenceImages.hashCode +
        (createdAt == null ? 0 : createdAt.hashCode);

  factory AppointmentSummaryResultDtoOutputSummary.fromJson(Map<String, dynamic> json) => _$AppointmentSummaryResultDtoOutputSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentSummaryResultDtoOutputSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum AppointmentSummaryResultDtoOutputSummaryTypeEnum {
@JsonValue(r'tattoo')
tattoo(r'tattoo'),
@JsonValue(r'sketch')
sketch(r'sketch'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AppointmentSummaryResultDtoOutputSummaryTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


