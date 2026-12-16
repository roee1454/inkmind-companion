//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'tick_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TickResultDtoOutput {
  /// Returns a new [TickResultDtoOutput] instance.
  TickResultDtoOutput({

    required  this.consultationFollowups,

    required  this.projectsLost,

    required  this.staffDigest,

    required  this.total,

     this.plan,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'consultationFollowups',
    required: true,
    includeIfNull: false,
  )


  final int consultationFollowups;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'projectsLost',
    required: true,
    includeIfNull: false,
  )


  final int projectsLost;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'staffDigest',
    required: true,
    includeIfNull: false,
  )


  final int staffDigest;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final int total;



  @JsonKey(
    
    name: r'plan',
    required: false,
    includeIfNull: false,
  )


  final List<Map<String, Object>>? plan;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TickResultDtoOutput &&
      other.consultationFollowups == consultationFollowups &&
      other.projectsLost == projectsLost &&
      other.staffDigest == staffDigest &&
      other.total == total &&
      other.plan == plan;

    @override
    int get hashCode =>
        consultationFollowups.hashCode +
        projectsLost.hashCode +
        staffDigest.hashCode +
        total.hashCode +
        plan.hashCode;

  factory TickResultDtoOutput.fromJson(Map<String, dynamic> json) => _$TickResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$TickResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

