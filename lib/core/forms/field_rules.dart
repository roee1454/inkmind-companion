/// The server's field validation (auth and staff DTOs) so the app can say it before the request. The server stays the authority.
abstract final class FieldRules {
  static String? name(String value) => value.trim().isEmpty ? 'שם מלא הוא שדה חובה' : null;

  static String? studioName(String value) => value.trim().isEmpty ? 'שם הסטודיו הוא שדה חובה' : null;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static String? email(String value) => _email.hasMatch(value.trim()) ? null : 'נא להזין אימייל תקין';

  static String? phone(String value) => value.trim().length >= 9 ? null : 'נא להזין מספר טלפון תקין';

  /// A new password (setup, reset, invite): at least 8 characters.
  static String? newPassword(String value) => value.length >= 8 ? null : 'הסיסמה חייבת להכיל לפחות 8 תווים';

  /// The password at login: only has to exist; whether it is right is the server's answer.
  static String? loginPassword(String value) => value.isEmpty ? 'נא להזין סיסמה' : null;
}
