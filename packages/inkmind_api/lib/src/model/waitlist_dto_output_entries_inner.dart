//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/waitlist_dto_output_entries_inner_window.dart';
import 'package:json_annotation/json_annotation.dart';

part 'waitlist_dto_output_entries_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WaitlistDtoOutputEntriesInner {
  /// Returns a new [WaitlistDtoOutputEntriesInner] instance.
  WaitlistDtoOutputEntriesInner({

    required  this.id,

    required  this.customerId,

    required  this.customerName,

    required  this.customerPhone,

    required  this.conversationId,

    required  this.status,

    required  this.place,

    required  this.artistId,

    required  this.artistName,

    required  this.wantedStart,

    required  this.window,

    required  this.currentAppointmentId,

    required  this.currentAppointmentStart,

    required  this.projectId,

    required  this.projectTitle,

    required  this.offeredStart,

    required  this.joinedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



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
    includeIfNull: true,
  )


  final String? customerPhone;



  @JsonKey(
    
    name: r'conversationId',
    required: true,
    includeIfNull: true,
  )


  final String? conversationId;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: WaitlistDtoOutputEntriesInnerStatusEnum.unknownDefaultOpenApi,
  )


  final WaitlistDtoOutputEntriesInnerStatusEnum status;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'place',
    required: true,
    includeIfNull: false,
  )


  final int place;



  @JsonKey(
    
    name: r'artistId',
    required: true,
    includeIfNull: true,
  )


  final String? artistId;



  @JsonKey(
    
    name: r'artistName',
    required: true,
    includeIfNull: true,
  )


  final String? artistName;



  @JsonKey(
    
    name: r'wantedStart',
    required: true,
    includeIfNull: true,
  )


  final DateTime? wantedStart;



  @JsonKey(
    
    name: r'window',
    required: true,
    includeIfNull: true,
  )


  final WaitlistDtoOutputEntriesInnerWindow? window;



  @JsonKey(
    
    name: r'currentAppointmentId',
    required: true,
    includeIfNull: true,
  )


  final String? currentAppointmentId;



  @JsonKey(
    
    name: r'currentAppointmentStart',
    required: true,
    includeIfNull: true,
  )


  final DateTime? currentAppointmentStart;



  @JsonKey(
    
    name: r'projectId',
    required: true,
    includeIfNull: true,
  )


  final String? projectId;



  @JsonKey(
    
    name: r'projectTitle',
    required: true,
    includeIfNull: true,
  )


  final String? projectTitle;



  @JsonKey(
    
    name: r'offeredStart',
    required: true,
    includeIfNull: true,
  )


  final DateTime? offeredStart;



  @JsonKey(
    
    name: r'joinedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime joinedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WaitlistDtoOutputEntriesInner &&
      other.id == id &&
      other.customerId == customerId &&
      other.customerName == customerName &&
      other.customerPhone == customerPhone &&
      other.conversationId == conversationId &&
      other.status == status &&
      other.place == place &&
      other.artistId == artistId &&
      other.artistName == artistName &&
      other.wantedStart == wantedStart &&
      other.window == window &&
      other.currentAppointmentId == currentAppointmentId &&
      other.currentAppointmentStart == currentAppointmentStart &&
      other.projectId == projectId &&
      other.projectTitle == projectTitle &&
      other.offeredStart == offeredStart &&
      other.joinedAt == joinedAt;

    @override
    int get hashCode =>
        id.hashCode +
        customerId.hashCode +
        (customerName == null ? 0 : customerName.hashCode) +
        (customerPhone == null ? 0 : customerPhone.hashCode) +
        (conversationId == null ? 0 : conversationId.hashCode) +
        status.hashCode +
        place.hashCode +
        (artistId == null ? 0 : artistId.hashCode) +
        (artistName == null ? 0 : artistName.hashCode) +
        (wantedStart == null ? 0 : wantedStart.hashCode) +
        (window == null ? 0 : window.hashCode) +
        (currentAppointmentId == null ? 0 : currentAppointmentId.hashCode) +
        (currentAppointmentStart == null ? 0 : currentAppointmentStart.hashCode) +
        (projectId == null ? 0 : projectId.hashCode) +
        (projectTitle == null ? 0 : projectTitle.hashCode) +
        (offeredStart == null ? 0 : offeredStart.hashCode) +
        joinedAt.hashCode;

  factory WaitlistDtoOutputEntriesInner.fromJson(Map<String, dynamic> json) => _$WaitlistDtoOutputEntriesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$WaitlistDtoOutputEntriesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum WaitlistDtoOutputEntriesInnerStatusEnum {
@JsonValue(r'watching')
watching(r'watching'),
@JsonValue(r'offered')
offered(r'offered'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const WaitlistDtoOutputEntriesInnerStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


