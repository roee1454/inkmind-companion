/// The server's field validation (auth and staff DTOs) so the app can say it before the request. The server stays the authority.
abstract final class FieldRules {
  static String? name(String value) => value.trim().isEmpty ? 'שם מלא הוא שדה חובה' : null;

  static String? studioName(String value) => value.trim().isEmpty ? 'שם הסטודיו הוא שדה חובה' : null;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static String? email(String value) => _email.hasMatch(value.trim()) ? null : 'נא להזין אימייל תקין';

  static String? phone(String value) => value.trim().length >= 9 ? null : 'נא להזין מספר טלפון תקין';

  /// The 6-digit sign-in code.
  static String? code(String value) => RegExp(r'^\d{6}$').hasMatch(value.trim()) ? null : 'הקוד מורכב מ-6 ספרות';
}
