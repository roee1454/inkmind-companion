//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'create_time_block_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateTimeBlockDto {
  /// Returns a new [CreateTimeBlockDto] instance.
  CreateTimeBlockDto({

    required  this.staffId,

    required  this.startTime,

    required  this.endTime,

     this.reason,
  });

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
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateTimeBlockDto &&
      other.staffId == staffId &&
      other.startTime == startTime &&
      other.endTime == endTime &&
      other.reason == reason;

    @override
    int get hashCode =>
        staffId.hashCode +
        startTime.hashCode +
        endTime.hashCode +
        reason.hashCode;

  factory CreateTimeBlockDto.fromJson(Map<String, dynamic> json) => _$CreateTimeBlockDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTimeBlockDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

