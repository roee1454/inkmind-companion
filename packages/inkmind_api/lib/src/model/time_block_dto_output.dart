//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'time_block_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TimeBlockDtoOutput {
  /// Returns a new [TimeBlockDtoOutput] instance.
  TimeBlockDtoOutput({

    required  this.id,

    required  this.staffId,

    required  this.startTime,

    required  this.endTime,

    required  this.reason,

    required  this.createdById,

    required  this.createdAt,

    required  this.conflictingAppointments,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'staffId',
    required: true,
    includeIfNull: false,
  )


  final String staffId;



  @JsonKey(
    
    name: r'startTime',
    required: true,
    includeIfNull: false,
  )


  final DateTime startTime;



  @JsonKey(
    
    name: r'endTime',
    required: true,
    includeIfNull: false,
  )


  final DateTime endTime;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: true,
  )


  final String? reason;



  @JsonKey(
    
    name: r'createdById',
    required: true,
    includeIfNull: true,
  )


  final String? createdById;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'conflictingAppointments',
    required: true,
    includeIfNull: false,
  )


  final int conflictingAppointments;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TimeBlockDtoOutput &&
      other.id == id &&
      other.staffId == staffId &&
      other.startTime == startTime &&
      other.endTime == endTime &&
      other.reason == reason &&
      other.createdById == createdById &&
      other.createdAt == createdAt &&
      other.conflictingAppointments == conflictingAppointments;

    @override
    int get hashCode =>
        id.hashCode +
        staffId.hashCode +
        startTime.hashCode +
        endTime.hashCode +
        (reason == null ? 0 : reason.hashCode) +
        (createdById == null ? 0 : createdById.hashCode) +
        createdAt.hashCode +
        conflictingAppointments.hashCode;

  factory TimeBlockDtoOutput.fromJson(Map<String, dynamic> json) => _$TimeBlockDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$TimeBlockDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

