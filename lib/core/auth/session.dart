enum StaffRole { owner, admin, staff }

/// The signed-in member, as the server's session carries it.
class SessionStaff {
  const SessionStaff({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.isAdmin,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final StaffRole role;
  final bool isAdmin;

  /// A name and a phone, which every member gives before using the app. A Google sign-in may start without them.
  bool get profileComplete => name.trim().isNotEmpty && (phone?.trim().isNotEmpty ?? false);

  SessionStaff copyWith({String? name, String? phone}) =>
      SessionStaff(id: id, name: name ?? this.name, email: email, phone: phone ?? this.phone, role: role, isAdmin: isAdmin);
}

/// What one sign-in, sign-up or refresh gives back.
class AuthSession {
  const AuthSession({required this.accessToken, required this.refreshToken, required this.staff});

  final String accessToken;

  /// Null on web: the server keeps it in a cookie.
  final String? refreshToken;
  final SessionStaff staff;
}

sealed class SessionState {
  const SessionState();
}

/// Looking for a stored session at startup.
class SessionLoading extends SessionState {
  const SessionLoading();
}

class SignedOut extends SessionState {
  const SignedOut({this.expired = false, this.userInitiated = false});

  /// The user was signed in and the server ended the session: the login page says so.
  final bool expired;

  /// The user chose to sign out: login does not offer to go back to the page they left.
  final bool userInitiated;
}

class SignedIn extends SessionState {
  const SignedIn(this.staff);

  final SessionStaff staff;
}

/// The stored session could not be checked (no connection): neither signed in nor out, retry instead.
class SessionUnavailable extends SessionState {
  const SessionUnavailable(this.error);

  final Object error;
}
