import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/forms/submit_state.dart';

/// The shared behaviour of the auth forms: validate, send, and sort a failure into a field message or a banner.
abstract class SubmitNotifier extends Notifier<SubmitState> {
  @override
  SubmitState build() => const SubmitState();

  /// Called as the user edits a field, so its message goes away.
  void clearField(String field) {
    if (!state.fieldErrors.containsKey(field) && state.error == null) return;
    state = SubmitState(fieldErrors: {...state.fieldErrors}..remove(field));
  }

  /// Runs [checks] (field -> message or null), then [action]. Returns true when the action succeeded.
  Future<bool> submit({required Map<String, String?> checks, required Future<void> Function() action}) async {
    final errors = failedChecks(checks);
    if (errors.isNotEmpty) {
      state = SubmitState(fieldErrors: errors);
      return false;
    }
    state = const SubmitState(submitting: true);
    try {
      await action();
      state = const SubmitState();
      return true;
    } on AppError catch (error) {
      state = stateAfterFailure(error);
      return false;
    }
  }
}
