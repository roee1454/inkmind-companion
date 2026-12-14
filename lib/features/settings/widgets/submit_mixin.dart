import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/forms/submit_state.dart';

import 'package:material_ui/material_ui.dart' show Widget;

import '../../../ui/ui.dart';

/// What every settings form does when "save" is pressed: check the fields, send, say it worked or show what the server
/// refused (under the field it names, or in a banner when it names none).
mixin SubmitMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  SubmitState submit = const SubmitState();

  bool get busy => submit.submitting;

  /// Runs [action] after the local [checks] passed. [codeFields] puts a server error code under one field instead of in
  /// the banner (`deposit_amount_required` belongs to the amount). Returns whether it was saved.
  Future<bool> send(
    Map<String, String?> checks,
    Future<void> Function() action, {
    String done = 'השינויים נשמרו',
    Map<String, String> codeFields = const {},
  }) async {
    final failed = failedChecks(checks);
    if (failed.isNotEmpty) {
      setState(() => submit = SubmitState(fieldErrors: failed));
      return false;
    }
    setState(() => submit = const SubmitState(submitting: true));
    try {
      await action();
      if (!mounted) return true;
      setState(() => submit = const SubmitState());
      AppToast.show(context, done);
      return true;
    } on AppError catch (e) {
      if (mounted) {
        final field = codeFields[e.code];
        setState(
          () => submit = field == null
              ? stateAfterFailure(e)
              : SubmitState(fieldErrors: {field: e.message}),
        );
      }
      return false;
    }
  }

  /// Forgets the message under a field once it is edited.
  void clearError(String field) {
    if (submit.fieldErrors.containsKey(field) || submit.error != null) {
      setState(
        () => submit = SubmitState(
          fieldErrors: {...submit.fieldErrors}..remove(field),
        ),
      );
    }
  }

  String? fieldError(String field) => submit.fieldErrors[field];

  /// The failure that belongs to no field, as a banner.
  Widget? get errorBanner => submit.error == null
      ? null
      : AppBanner(message: submit.error!.message, tone: FeedbackTone.danger);
}
