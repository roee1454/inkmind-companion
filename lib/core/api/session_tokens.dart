/// What the HTTP layer needs from the signed-in session. The session controller implements it.
abstract interface class SessionTokens {
  String? get accessToken;

  /// Gets a new access token; true when it worked, false when the user has to sign in again.
  Future<bool> refresh();
}

/// Used until a session exists: sends no token and cannot refresh.
class NoSession implements SessionTokens {
  const NoSession();

  @override
  String? get accessToken => null;

  @override
  Future<bool> refresh() async => false;
}

/// The access token lives in memory only. The session controller fills it in and supplies [refresher].
class TokenHolder implements SessionTokens {
  @override
  String? accessToken;

  Future<bool> Function()? refresher;

  @override
  Future<bool> refresh() async => await refresher?.call() ?? false;
}
