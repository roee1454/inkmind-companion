import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../bot_cards/modals/decision_forms.dart' show EstimateForm, sendEstimate;
import '../../chats/modals/sheet_frame.dart';
import '../data/project_models.dart';
import '../logic/booking_logic.dart';
import '../logic/project_format.dart';
import '../state/projects_state.dart';

/// The button that opens the estimate, wherever it stands.
const sendEstimateLabel = 'שליחת הערכה';

/// The estimate of the tattoo, usually after its consultation: the customer gets it and the bot finds a time with them.
Future<void> showProjectEstimate(BuildContext context, ProjectDetail detail) async {
  final sent = await showSheet<bool>(context, (_) => ProjectEstimateSheet(detail: detail));
  if (sent == true && context.mounted) AppToast.show(context, 'ההערכה נשלחה, והבוט ימשיך עם הלקוח למועד');
}

/// `POST /projects/:id/estimate`, with the same form as the decision card of an estimate.
class ProjectEstimateSheet extends ConsumerWidget {
  const ProjectEstimateSheet({super.key, required this.detail});
  final ProjectDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finance = ref.watch(projectFinanceProvider(detail.id)).value;
    final actions = ref.watch(projectActionsProvider);
    return EstimateForm(
      priceMin: detail.quoteMin,
      priceMax: detail.quoteMax,
      sessions: detail.estimatedSessions,
      paid: finance == null ? 0 : paidBeforeFirst(finance),
      onSend: (terms) async {
        try {
          await actions.sendEstimate(detail.id, terms);
          return null;
        } on AppError catch (e) {
          return e;
        }
      },
      onSent: () {
        if (context.mounted) Navigator.of(context).pop(true);
      },
      layout: (context, form) => SheetFrame(
        title: 'הערכת מחיר · ${customerLabel(detail.customerName, detail.customerPhone)}',
        footer: SheetActions(primaryLabel: sendEstimate, onPrimary: form.send, loading: form.busy, secondaryLabel: 'ביטול', onSecondary: () => Navigator.of(context).pop(false)),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.lg,
          children: [
            if (form.error != null) AppBanner(message: form.error!, tone: FeedbackTone.danger),
            Text('הבוט שולח את ההערכה ללקוח בוואטסאפ, ואז מוצא איתו מועד לסשן הראשון.', style: context.under.copyWith(color: context.colors.textSecondary)),
            form.fields,
          ],
        ),
      ),
    );
  }
}
