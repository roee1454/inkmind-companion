/// Every failure the app shows: the server's `problem+json` (stable [code], Hebrew [message]) or a client-side one.
class AppError implements Exception {
  const AppError({required this.code, required this.message, this.status, this.fields = const {}});

  /// The server's machine code, for example `invalid_credentials`, or `network` / `unexpected` raised here.
  final String code;

  /// Hebrew text meant for the user.
  final String message;

  final int? status;

  /// Per-field messages of a `validation_failed` response, keyed by the server's field path.
  final Map<String, String> fields;

  static const network = AppError(code: 'network', message: 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.');
  static const unexpected = AppError(code: 'unexpected', message: 'אירעה שגיאה. נסו שוב.');

  static bool isNetwork(Object? error) => error is AppError && error.code == network.code;

  @override
  String toString() => 'AppError($code${status == null ? '' : ', $status'}): $message';
}
