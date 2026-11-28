import '../errors/app_error.dart';

/// One form's state: a message per field, a banner for a failure that belongs to no field, and whether it is sending.
class SubmitState {
  const SubmitState({this.fieldErrors = const {}, this.error, this.submitting = false});

  final Map<String, String> fieldErrors;

  /// A server or network failure to show above the form.
  final AppError? error;
  final bool submitting;
}

/// The checks that failed, as field -> message.
Map<String, String> failedChecks(Map<String, String?> checks) => {
  for (final e in checks.entries)
    if (e.value != null) e.key: e.value!,
};

/// What to show after [error]: a message per field for `validation_failed`, otherwise a banner.
SubmitState stateAfterFailure(AppError error) => error.code == 'validation_failed' && error.fields.isNotEmpty
    ? SubmitState(fieldErrors: error.fields)
    : SubmitState(error: error);
