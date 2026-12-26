import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/google/google_sign_in_errors.dart';
import '../../../core/auth/google/google_sign_in_service.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/routing/route_guard.dart';
import '../../../ui/ui.dart';
import '../state/google_sign_in_form.dart';

/// The web app's return from Google (`/auth/google?code=` or `?error=`): trades the code for a session, then the router
/// moves on. A refusal goes back to the login page, which shows why. Meanwhile it is the app's loading screen, so the
/// way in from Google reads as one wait and not as two pages.
///
/// The page the person was on their way to before Google goes into the address, where the router looks for it.
class GoogleReturnScreen extends ConsumerStatefulWidget {
  const GoogleReturnScreen({super.key, required this.query});

  final Map<String, String> query;

  @override
  ConsumerState<GoogleReturnScreen> createState() => _GoogleReturnScreenState();
}

class _GoogleReturnScreenState extends ConsumerState<GoogleReturnScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_complete);
  }

  Future<void> _complete() async {
    if (!mounted) return;
    final query = widget.query;
    final from = ref.read(googleSignInServiceProvider).takeReturnPath();
    if (from != null) context.go(Uri(path: Paths.googleReturn, queryParameters: {...query, fromParam: from}).toString());
    try {
      await ref.read(sessionProvider.notifier).completeGoogleReturn(query);
    } on AppError catch (error) {
      if (!mounted) return;
      ref.read(googleReturnErrorProvider.notifier).show(error.code == googleCancelled.code ? null : error);
      context.go(Uri(path: Paths.login, queryParameters: from == null ? null : {fromParam: from}).toString());
    }
  }

  @override
  Widget build(BuildContext context) => const AppLoadingPage(title: 'מסיימים את הכניסה');
}
