//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_closure_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateClosureDto {
  /// Returns a new [UpdateClosureDto] instance.
  UpdateClosureDto({

     this.date,

     this.reason,
  });

  @JsonKey(
    
    name: r'date',
    required: false,
    includeIfNull: false,
  )


  final String? date;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateClosureDto &&
      other.date == date &&
      other.reason == reason;

    @override
    int get hashCode =>
        date.hashCode +
        (reason == null ? 0 : reason.hashCode);

  factory UpdateClosureDto.fromJson(Map<String, dynamic> json) => _$UpdateClosureDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateClosureDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

