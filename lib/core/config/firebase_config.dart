/// The Firebase project that carries the iPhone app's pushes, given at build time with `--dart-define` (each value is in
/// the project's GoogleService-Info.plist). Web and Android do not use Firebase. A build without them has no pushes.
class FirebaseConfig {
  const FirebaseConfig({required this.appId, required this.apiKey, required this.projectId, required this.senderId});

  final String appId;
  final String apiKey;
  final String projectId;
  final String senderId;

  static const fromEnvironment = FirebaseConfig(
    appId: String.fromEnvironment('FIREBASE_IOS_APP_ID'),
    apiKey: String.fromEnvironment('FIREBASE_IOS_API_KEY'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    senderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
  );

  /// Whether Firebase would take these values. Its native side checks the shape of the app id and the key and closes the
  /// app when it is wrong, which Dart cannot catch, so a missing or mistyped value is stopped here.
  bool get isUsable =>
      RegExp(r'^1:\d+:ios:[0-9a-fA-F]+$').hasMatch(appId) &&
      RegExp(r'^A[A-Za-z0-9_-]{38}$').hasMatch(apiKey) &&
      projectId.isNotEmpty &&
      RegExp(r'^\d+$').hasMatch(senderId);
}
