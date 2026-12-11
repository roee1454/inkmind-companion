import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import '../../calendar/data/calendar_models.dart';
import '../../calendar/data/calendar_repository.dart';
import '../../projects/data/project_models.dart';
import '../../projects/data/projects_repository.dart';
import 'payment_models.dart';

/// How far back and ahead the page looks for appointments that still wait for their deposit. An open appointment from the
/// last two weeks is still shown: nobody closed it, so the deposit is still the studio's to chase.
const depositLookBack = Duration(days: 14);
const depositLookAhead = Duration(days: 180);

/// Everything the payments page asks the server. It reuses the projects and calendar repositories for the two reads;
/// the only write is marking a deposit as received.
class PaymentsRepository {
  PaymentsRepository(this._api, this._projects, this._calendar);
  final InkmindApi _api;
  final ProjectsRepository _projects;
  final CalendarRepository _calendar;

  /// Who owes what and which deposits are missing. Both reads must succeed: half a page would mislead the totals.
  Future<PaymentsOverview> overview({DateTime? now}) => guard(() async {
    final at = now ?? DateTime.now();
    final results = await Future.wait<Object>([
      _projects.board(),
      _calendar.appointments(from: at.subtract(depositLookBack), to: at.add(depositLookAhead)),
    ]);
    final board = results[0] as ProjectBoard;
    final appointments = results[1] as List<Appointment>;
    final debts = <DebtRow>[
      for (final p in board.projects)
        if (p.due > 0)
          DebtRow(
            projectId: p.projectId,
            title: p.title,
            stage: p.stage,
            customerId: p.customerId,
            customerName: p.customerName,
            customerPhone: p.customerPhone,
            conversationId: p.conversationId,
            staffName: p.staffName,
            lastSessionAt: p.lastSessionAt,
            nextAppointmentAt: p.nextAppointmentAt,
            lostReason: p.lostReason,
            due: p.due,
            credit: p.credit,
          ),
    ]..sort((a, b) => b.due.compareTo(a.due));
    final deposits = <DepositRow>[
      for (final a in appointments)
        if (a.isOpen && (a.deposit ?? 0) > 0 && !a.hasDeposit)
          DepositRow(
            appointmentId: a.id,
            customerId: a.customerId,
            customerName: a.clientName,
            customerPhone: a.clientPhone,
            start: a.start,
            amount: a.deposit!,
            kind: a.kind.value,
            status: a.status.value,
            chatId: a.chatId,
            staffName: a.staffName,
            style: a.style,
          ),
    ]..sort((a, b) => a.start.compareTo(b.start));
    return PaymentsOverview(debts: debts, deposits: deposits);
  });

  /// Records the deposit as received in the payments ledger. [amount] replaces the asked-for amount when it differs.
  Future<void> markDepositPaid(String appointmentId, {int? amount}) => guard(() async {
    await _api.getAppointmentsApi().appointmentsControllerUpdate(
      id: appointmentId,
      updateAppointmentDto: UpdateAppointmentDto(depositPaid: true, depositAmount: amount),
    );
  });
}

final paymentsRepositoryProvider = Provider<PaymentsRepository>(
  (ref) => PaymentsRepository(ref.watch(apiClientProvider).api, ref.watch(projectsRepositoryProvider), ref.watch(calendarRepositoryProvider)),
);
