//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'google_sync_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GoogleSyncResultDtoOutput {
  /// Returns a new [GoogleSyncResultDtoOutput] instance.
  GoogleSyncResultDtoOutput({

    required  this.ok,

    required  this.syncStatus,
  });

  @JsonKey(
    
    name: r'ok',
    required: true,
    includeIfNull: false,
  )


  final bool ok;



  @JsonKey(
    
    name: r'syncStatus',
    required: true,
    includeIfNull: true,
  unknownEnumValue: GoogleSyncResultDtoOutputSyncStatusEnum.unknownDefaultOpenApi,
  )


  final GoogleSyncResultDtoOutputSyncStatusEnum? syncStatus;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GoogleSyncResultDtoOutput &&
      other.ok == ok &&
      other.syncStatus == syncStatus;

    @override
    int get hashCode =>
        ok.hashCode +
        (syncStatus == null ? 0 : syncStatus.hashCode);

  factory GoogleSyncResultDtoOutput.fromJson(Map<String, dynamic> json) => _$GoogleSyncResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$GoogleSyncResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum GoogleSyncResultDtoOutputSyncStatusEnum {
@JsonValue(r'synced')
synced(r'synced'),
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'push_failed')
pushFailed(r'push_failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const GoogleSyncResultDtoOutputSyncStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


