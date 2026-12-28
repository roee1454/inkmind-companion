//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_appointment_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateAppointmentDto {
  /// Returns a new [UpdateAppointmentDto] instance.
  UpdateAppointmentDto({

     this.customerId,

     this.staffId,

     this.startTime,

     this.durationMinutes,

     this.kind,

     this.tattooDescription,

     this.priceMin,

     this.priceMax,

     this.depositAmount,

     this.status,

     this.depositPaid,

     this.notes,

     this.allowException,

     this.leadName,

     this.leadPhone,

     this.healthDeclarationSigned,

     this.healthDeclarationDate,

     this.healthDeclarationFileUrl,

     this.notifyCustomer,
  });

  @JsonKey(
    
    name: r'customerId',
    required: false,
    includeIfNull: false,
  )


  final String? customerId;



  @JsonKey(
    
    name: r'staffId',
    required: false,
    includeIfNull: false,
  )


  final String? staffId;



  @JsonKey(
    
    name: r'startTime',
    required: false,
    includeIfNull: false,
  )


  final DateTime? startTime;



          // minimum: 5
          // maximum: 1440
  @JsonKey(
    
    name: r'durationMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? durationMinutes;



  @JsonKey(
    
    name: r'kind',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateAppointmentDtoKindEnum.unknownDefaultOpenApi,
  )


  final UpdateAppointmentDtoKindEnum? kind;



  @JsonKey(
    
    name: r'tattooDescription',
    required: false,
    includeIfNull: false,
  )


  final String? tattooDescription;



          // minimum: 0
          // maximum: 1000000
  @JsonKey(
    
    name: r'priceMin',
    required: false,
    includeIfNull: false,
  )


  final int? priceMin;



          // minimum: 0
          // maximum: 1000000
  @JsonKey(
    
    name: r'priceMax',
    required: false,
    includeIfNull: false,
  )


  final int? priceMax;



          // minimum: 0
          // maximum: 1000000
  @JsonKey(
    
    name: r'depositAmount',
    required: false,
    includeIfNull: false,
  )


  final int? depositAmount;



  @JsonKey(
    
    name: r'status',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateAppointmentDtoStatusEnum.unknownDefaultOpenApi,
  )


  final UpdateAppointmentDtoStatusEnum? status;



  @JsonKey(
    
    name: r'depositPaid',
    required: false,
    includeIfNull: false,
  )


  final bool? depositPaid;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;



  @JsonKey(
    
    name: r'allowException',
    required: false,
    includeIfNull: false,
  )


  final bool? allowException;



  @JsonKey(
    
    name: r'leadName',
    required: false,
    includeIfNull: false,
  )


  final String? leadName;



  @JsonKey(
    
    name: r'leadPhone',
    required: false,
    includeIfNull: false,
  )


  final String? leadPhone;



  @JsonKey(
    
    name: r'healthDeclarationSigned',
    required: false,
    includeIfNull: false,
  )


  final bool? healthDeclarationSigned;



  @JsonKey(
    
    name: r'healthDeclarationDate',
    required: false,
    includeIfNull: false,
  )


  final DateTime? healthDeclarationDate;



  @JsonKey(
    
    name: r'healthDeclarationFileUrl',
    required: false,
    includeIfNull: false,
  )


  final String? healthDeclarationFileUrl;



  @JsonKey(
    
    name: r'notifyCustomer',
    required: false,
    includeIfNull: false,
  )


  final bool? notifyCustomer;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateAppointmentDto &&
      other.customerId == customerId &&
      other.staffId == staffId &&
      other.startTime == startTime &&
      other.durationMinutes == durationMinutes &&
      other.kind == kind &&
      other.tattooDescription == tattooDescription &&
      other.priceMin == priceMin &&
      other.priceMax == priceMax &&
      other.depositAmount == depositAmount &&
      other.status == status &&
      other.depositPaid == depositPaid &&
      other.notes == notes &&
      other.allowException == allowException &&
      other.leadName == leadName &&
      other.leadPhone == leadPhone &&
      other.healthDeclarationSigned == healthDeclarationSigned &&
      other.healthDeclarationDate == healthDeclarationDate &&
      other.healthDeclarationFileUrl == healthDeclarationFileUrl &&
      other.notifyCustomer == notifyCustomer;

    @override
    int get hashCode =>
        customerId.hashCode +
        (staffId == null ? 0 : staffId.hashCode) +
        startTime.hashCode +
        durationMinutes.hashCode +
        kind.hashCode +
        tattooDescription.hashCode +
        (priceMin == null ? 0 : priceMin.hashCode) +
        (priceMax == null ? 0 : priceMax.hashCode) +
        (depositAmount == null ? 0 : depositAmount.hashCode) +
        status.hashCode +
        depositPaid.hashCode +
        notes.hashCode +
        allowException.hashCode +
        leadName.hashCode +
        leadPhone.hashCode +
        healthDeclarationSigned.hashCode +
        (healthDeclarationDate == null ? 0 : healthDeclarationDate.hashCode) +
        (healthDeclarationFileUrl == null ? 0 : healthDeclarationFileUrl.hashCode) +
        notifyCustomer.hashCode;

  factory UpdateAppointmentDto.fromJson(Map<String, dynamic> json) => _$UpdateAppointmentDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateAppointmentDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum UpdateAppointmentDtoKindEnum {
@JsonValue(r'consultation')
consultation(r'consultation'),
@JsonValue(r'session')
session(r'session'),
@JsonValue(r'touch_up')
touchUp(r'touch_up'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UpdateAppointmentDtoKindEnum(this.value);

final String value;

@override
String toString() => value;
}



enum UpdateAppointmentDtoStatusEnum {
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

const UpdateAppointmentDtoStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


