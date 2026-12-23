//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_studio_settings_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateStudioSettingsDto {
  /// Returns a new [UpdateStudioSettingsDto] instance.
  UpdateStudioSettingsDto({

    required  this.studioName,

     this.address,
  });

  @JsonKey(
    
    name: r'studioName',
    required: true,
    includeIfNull: false,
  )


  final String studioName;



  @JsonKey(
    
    name: r'address',
    required: false,
    includeIfNull: false,
  )


  final String? address;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateStudioSettingsDto &&
      other.studioName == studioName &&
      other.address == address;

    @override
    int get hashCode =>
        studioName.hashCode +
        (address == null ? 0 : address.hashCode);

  factory UpdateStudioSettingsDto.fromJson(Map<String, dynamic> json) => _$UpdateStudioSettingsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateStudioSettingsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

