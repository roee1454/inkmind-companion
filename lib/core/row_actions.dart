import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'errors/app_error.dart';

ProviderContainer providersOf(BuildContext context) => ProviderScope.containerOf(context, listen: false);

/// Where a toast can be shown from once the row or the page that [context] is of may be gone.
BuildContext lastingContext(BuildContext context) => Navigator.of(context, rootNavigator: true).context;

/// What can be done with one row of a list from the list itself: what a finger pulls out from under it, and what its menu
/// holds. A row may be gone by the time something was done, and an "undo" always comes after that, so this keeps the
/// app's own providers and a context that stays.
abstract class RowActions {
  RowActions(this.context) : app = providersOf(context), page = lastingContext(context);

  /// The row's own: to open something from it, at once.
  final BuildContext context;
  final ProviderContainer app;
  final BuildContext page;

  /// Finger moving left: a light mark, or the way across to the conversation and the customer.
  List<PullAction> get left => const [];

  /// Finger moving right: what moves the thing forward or finishes with it.
  List<PullAction> get right => const [];

  /// Everything, for a long press and for the right mouse button. What cannot be taken back is only here.
  List<AppMenuEntry> get menu;

  /// Runs [job] and says [done], with a way back when there is one, or what went wrong. True when it went well.
  Future<bool> attempt(Future<void> Function() job, {String? done, Future<void> Function()? undo}) async {
    try {
      await job();
    } catch (e) {
      if (page.mounted) AppToast.show(page, e is AppError ? e.message : AppError.unexpected.message, tone: FeedbackTone.danger);
      return false;
    }
    if (done != null && page.mounted) {
      AppToast.show(
        page,
        done,
        duration: Duration(seconds: undo == null ? 4 : 5),
        actionLabel: undo == null ? null : 'ביטול',
        onAction: undo == null ? null : () => attempt(undo),
      );
    }
    return true;
  }
}
