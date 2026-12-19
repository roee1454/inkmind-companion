import 'dart:async';

import 'package:companion/core/auth/auth_repository.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/auth/token_store.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/core/platform/url_opener.dart';
import 'package:companion/features/auth/data/account_repository.dart';
import 'package:companion/features/onboarding/data/onboarding_models.dart';
import 'package:companion/features/onboarding/data/onboarding_repository.dart';
import 'package:companion/core/studio/studio_repository.dart';

const ownerStaff = SessionStaff(id: 's1', name: 'דנה כהן', email: 'dana@studio.com', phone: '050-1234567', role: StaffRole.owner, isAdmin: true);

AuthSession sessionOf({String access = 'access-1', String? refresh = 'refresh-1'}) =>
    AuthSession(accessToken: access, refreshToken: refresh, staff: ownerStaff);

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore({this.token, this.usesCookie = false});

  String? token;
  @override
  final bool usesCookie;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String refreshToken) async => token = refreshToken;

  @override
  Future<void> clear() async => token = null;
}

/// Scripted answers for the auth routes; every call is recorded.
class FakeAuthRepository implements AuthRepository {
  bool needsBootstrapAnswer = false;
  Object? needsBootstrapError;
  AuthSession Function(String? token) onRefresh = (_) => sessionOf();
  Object? codeError;
  Object? verifyError;
  Completer<void>? holdVerify;
  int codeWait = 60;
  final calls = <String>[];

  @override
  Future<bool> needsBootstrap() async {
    calls.add('needsBootstrap');
    if (needsBootstrapError != null) throw needsBootstrapError!;
    return needsBootstrapAnswer;
  }

  @override
  Future<int> requestCode(String email) async {
    calls.add('requestCode:$email');
    if (codeError != null) throw codeError!;
    return codeWait;
  }

  @override
  Future<AuthSession> verifyCode({required String email, required String code}) async {
    calls.add('verifyCode:$email|$code');
    if (holdVerify != null) await holdVerify!.future;
    if (verifyError != null) throw verifyError!;
    return sessionOf();
  }

  @override
  Future<AuthSession> refresh(String? refreshToken) async {
    calls.add('refresh:$refreshToken');
    await Future<void>.delayed(Duration.zero);
    return onRefresh(refreshToken);
  }

  @override
  Future<void> logout(String? refreshToken) async => calls.add('logout');
}

class FakeStudioRepository implements StudioRepository {
  FakeStudioRepository({this.completed = true});

  bool completed;
  Object? nameError;
  final named = <String>[];

  @override
  Future<bool> isOnboardingCompleted() async => completed;

  @override
  Future<void> nameStudio(String studioName) async {
    named.add(studioName);
    if (nameError != null) throw nameError!;
  }
}

/// Scripted answers for setup and invites. Set a `*Error` to make that call fail; `gate` holds calls open.
class FakeAccountRepository implements AccountRepository {
  Object? bootstrapCodeError;
  Object? bootstrapError;
  Object? acceptError;
  Object? verifyError;
  InviteCheck invite = const InviteCheck.valid(name: 'יעל לוי', email: 'yael@studio.com', role: StaffRole.staff);
  Completer<void>? gate;
  final calls = <String>[];

  Future<void> _maybeWait() async {
    if (gate != null) await gate!.future;
  }

  @override
  Future<int> requestBootstrapCode(String email) async {
    calls.add('requestBootstrapCode:$email');
    await _maybeWait();
    if (bootstrapCodeError != null) throw bootstrapCodeError!;
    return 60;
  }

  @override
  Future<AuthSession> bootstrap({required String name, required String email, required String phone, required String code}) async {
    calls.add('bootstrap:$name|$email|$phone|$code');
    await _maybeWait();
    if (bootstrapError != null) throw bootstrapError!;
    return sessionOf();
  }

  @override
  Future<InviteCheck> verifyInvite(String token) async {
    calls.add('verifyInvite:$token');
    if (verifyError != null) throw verifyError!;
    return invite;
  }

  @override
  Future<AuthSession> acceptInvite({required String token, required String phone}) async {
    calls.add('acceptInvite:$token|$phone');
    await _maybeWait();
    if (acceptError != null) throw acceptError!;
    return sessionOf();
  }

  @override
  Future<({String name, String? phone})> completeProfile({required String staffId, required String name, required String phone}) async {
    calls.add('completeProfile:$staffId|$name|$phone');
    await _maybeWait();
    return (name: name, phone: phone);
  }
}

/// Scripted first-run wizard server: what is missing, what was saved, and the calendar and team answers.
class FakeOnboardingRepository implements OnboardingRepository {
  List<OnboardingGap> gapList = const [
    OnboardingGap(step: GapStep.portfolio, message: 'חסר קישור לתיק עבודות או לאינסטגרם.'),
    OnboardingGap(step: GapStep.hours, message: 'לא הוגדר אף יום עבודה.'),
  ];
  MemberProfile profileAnswer = const MemberProfile(phone: '050-1234567', portfolioUrl: null, workHours: []);
  bool calendarConnectedAnswer = false;
  String authUrl = 'https://accounts.google.test/consent';
  Object? loadError;
  Object? saveError;
  Object? connectError;
  Object? completeError;
  Object? inviteError;
  TeamInvite inviteAnswer = const TeamInvite(inviteUrl: 'https://app.test/invite?token=abc', emailSent: true);
  final calls = <String>[];
  final savedHours = <WorkWindow>[];
  final invited = <String>[];

  @override
  Future<List<OnboardingGap>> gaps() async {
    if (loadError != null) throw loadError!;
    return gapList;
  }

  @override
  Future<MemberProfile> profile(String staffId) async => profileAnswer;

  @override
  Future<void> saveProfile(String staffId, {String? phone, String? portfolioUrl, List<WorkWindow>? workHours}) async {
    if (saveError != null) throw saveError!;
    if (phone != null) calls.add('phone:$phone');
    if (portfolioUrl != null) calls.add('portfolio:$portfolioUrl');
    if (workHours != null) {
      calls.add('hours:${workHours.length}');
      savedHours
        ..clear()
        ..addAll(workHours);
    }
  }

  @override
  Future<String> calendarAuthUrl(String staffId) async {
    calls.add('calendarConnect');
    if (connectError != null) throw connectError!;
    return authUrl;
  }

  @override
  Future<bool> calendarConnected(String staffId) async => calendarConnectedAnswer;

  @override
  Future<void> disconnectCalendar(String staffId) async {
    calls.add('calendarDisconnect');
    calendarConnectedAnswer = false;
  }

  @override
  Future<TeamInvite> inviteMember({required String name, required String email, required InviteRole role}) async {
    if (inviteError != null) throw inviteError!;
    invited.add('$name|$email|${role.name}');
    return inviteAnswer;
  }

  @override
  Future<void> complete() async {
    calls.add('complete');
    if (completeError != null) throw completeError!;
  }
}

class FakeUrlOpener implements UrlOpener {
  bool result = true;
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return result;
  }
}

const rejected = AppError(code: 'token_invalid', message: 'ההתחברות פגה. יש להתחבר מחדש.', status: 401);
