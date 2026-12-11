//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/active_project_result_dto_output_active_project_awaiting_close.dart';
import 'package:json_annotation/json_annotation.dart';

part 'active_project_result_dto_output_active_project.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActiveProjectResultDtoOutputActiveProject {
  /// Returns a new [ActiveProjectResultDtoOutputActiveProject] instance.
  ActiveProjectResultDtoOutputActiveProject({

    required  this.projectId,

    required  this.title,

    required  this.stage,

    required  this.stageChangedAt,

    required  this.customerId,

    required  this.customerName,

    required  this.customerPhone,

    required  this.source_,

    required  this.conversationId,

    required  this.staffId,

    required  this.staffName,

    required  this.quoteMin,

    required  this.quoteMax,

    required  this.nextAppointmentAt,

    required  this.awaitingClose,

    required  this.sessionsDone,

    required  this.estimatedSessions,

    required  this.lastSessionAt,

    required  this.lostReason,

    required  this.lostNote,

    required  this.due,

    required  this.credit,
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
    
    name: r'stage',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ActiveProjectResultDtoOutputActiveProjectStageEnum.unknownDefaultOpenApi,
  )


  final ActiveProjectResultDtoOutputActiveProjectStageEnum stage;



  @JsonKey(
    
    name: r'stageChangedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? stageChangedAt;



  @JsonKey(
    
    name: r'customerId',
    required: true,
    includeIfNull: false,
  )


  final String customerId;



  @JsonKey(
    
    name: r'customerName',
    required: true,
    includeIfNull: true,
  )


  final String? customerName;



  @JsonKey(
    
    name: r'customerPhone',
    required: true,
    includeIfNull: false,
  )


  final String customerPhone;



  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: true,
  )


  final String? source_;



  @JsonKey(
    
    name: r'conversationId',
    required: true,
    includeIfNull: true,
  )


  final String? conversationId;



  @JsonKey(
    
    name: r'staffId',
    required: true,
    includeIfNull: true,
  )


  final String? staffId;



  @JsonKey(
    
    name: r'staffName',
    required: true,
    includeIfNull: true,
  )


  final String? staffName;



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



  @JsonKey(
    
    name: r'nextAppointmentAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? nextAppointmentAt;



  @JsonKey(
    
    name: r'awaitingClose',
    required: true,
    includeIfNull: true,
  )


  final ActiveProjectResultDtoOutputActiveProjectAwaitingClose? awaitingClose;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'sessionsDone',
    required: true,
    includeIfNull: false,
  )


  final int sessionsDone;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'estimatedSessions',
    required: true,
    includeIfNull: true,
  )


  final int? estimatedSessions;



  @JsonKey(
    
    name: r'lastSessionAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? lastSessionAt;



  @JsonKey(
    
    name: r'lostReason',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ActiveProjectResultDtoOutputActiveProjectLostReasonEnum.unknownDefaultOpenApi,
  )


  final ActiveProjectResultDtoOutputActiveProjectLostReasonEnum? lostReason;



  @JsonKey(
    
    name: r'lostNote',
    required: true,
    includeIfNull: true,
  )


  final String? lostNote;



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
    bool operator ==(Object other) => identical(this, other) || other is ActiveProjectResultDtoOutputActiveProject &&
      other.projectId == projectId &&
      other.title == title &&
      other.stage == stage &&
      other.stageChangedAt == stageChangedAt &&
      other.customerId == customerId &&
      other.customerName == customerName &&
      other.customerPhone == customerPhone &&
      other.source_ == source_ &&
      other.conversationId == conversationId &&
      other.staffId == staffId &&
      other.staffName == staffName &&
      other.quoteMin == quoteMin &&
      other.quoteMax == quoteMax &&
      other.nextAppointmentAt == nextAppointmentAt &&
      other.awaitingClose == awaitingClose &&
      other.sessionsDone == sessionsDone &&
      other.estimatedSessions == estimatedSessions &&
      other.lastSessionAt == lastSessionAt &&
      other.lostReason == lostReason &&
      other.lostNote == lostNote &&
      other.due == due &&
      other.credit == credit;

    @override
    int get hashCode =>
        projectId.hashCode +
        title.hashCode +
        stage.hashCode +
        (stageChangedAt == null ? 0 : stageChangedAt.hashCode) +
        customerId.hashCode +
        (customerName == null ? 0 : customerName.hashCode) +
        customerPhone.hashCode +
        (source_ == null ? 0 : source_.hashCode) +
        (conversationId == null ? 0 : conversationId.hashCode) +
        (staffId == null ? 0 : staffId.hashCode) +
        (staffName == null ? 0 : staffName.hashCode) +
        (quoteMin == null ? 0 : quoteMin.hashCode) +
        (quoteMax == null ? 0 : quoteMax.hashCode) +
        (nextAppointmentAt == null ? 0 : nextAppointmentAt.hashCode) +
        (awaitingClose == null ? 0 : awaitingClose.hashCode) +
        sessionsDone.hashCode +
        (estimatedSessions == null ? 0 : estimatedSessions.hashCode) +
        (lastSessionAt == null ? 0 : lastSessionAt.hashCode) +
        (lostReason == null ? 0 : lostReason.hashCode) +
        (lostNote == null ? 0 : lostNote.hashCode) +
        due.hashCode +
        credit.hashCode;

  factory ActiveProjectResultDtoOutputActiveProject.fromJson(Map<String, dynamic> json) => _$ActiveProjectResultDtoOutputActiveProjectFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveProjectResultDtoOutputActiveProjectToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ActiveProjectResultDtoOutputActiveProjectStageEnum {
@JsonValue(r'inquiry')
inquiry(r'inquiry'),
@JsonValue(r'consultation_scheduled')
consultationScheduled(r'consultation_scheduled'),
@JsonValue(r'consultation_done')
consultationDone(r'consultation_done'),
@JsonValue(r'quoted')
quoted(r'quoted'),
@JsonValue(r'booked')
booked(r'booked'),
@JsonValue(r'in_progress')
inProgress(r'in_progress'),
@JsonValue(r'completed')
completed(r'completed'),
@JsonValue(r'lost')
lost(r'lost'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ActiveProjectResultDtoOutputActiveProjectStageEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ActiveProjectResultDtoOutputActiveProjectLostReasonEnum {
@JsonValue(r'price')
price(r'price'),
@JsonValue(r'no_response')
noResponse(r'no_response'),
@JsonValue(r'chose_other_studio')
choseOtherStudio(r'chose_other_studio'),
@JsonValue(r'customer_cancelled')
customerCancelled(r'customer_cancelled'),
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ActiveProjectResultDtoOutputActiveProjectLostReasonEnum(this.value);

final String value;

@override
String toString() => value;
}


