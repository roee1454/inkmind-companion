//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_project_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateProjectDto {
  /// Returns a new [UpdateProjectDto] instance.
  UpdateProjectDto({

     this.title,

     this.quoteMin,

     this.quoteMax,

     this.estimatedSessions,
  });

  @JsonKey(
    
    name: r'title',
    required: false,
    includeIfNull: false,
  )


  final String? title;



          // maximum: 1000000
  @JsonKey(
    
    name: r'quoteMin',
    required: false,
    includeIfNull: false,
  )


  final int? quoteMin;



          // maximum: 1000000
  @JsonKey(
    
    name: r'quoteMax',
    required: false,
    includeIfNull: false,
  )


  final int? quoteMax;



          // minimum: 1
          // maximum: 50
  @JsonKey(
    
    name: r'estimatedSessions',
    required: false,
    includeIfNull: false,
  )


  final int? estimatedSessions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateProjectDto &&
      other.title == title &&
      other.quoteMin == quoteMin &&
      other.quoteMax == quoteMax &&
      other.estimatedSessions == estimatedSessions;

    @override
    int get hashCode =>
        title.hashCode +
        (quoteMin == null ? 0 : quoteMin.hashCode) +
        (quoteMax == null ? 0 : quoteMax.hashCode) +
        (estimatedSessions == null ? 0 : estimatedSessions.hashCode);

  factory UpdateProjectDto.fromJson(Map<String, dynamic> json) => _$UpdateProjectDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProjectDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

