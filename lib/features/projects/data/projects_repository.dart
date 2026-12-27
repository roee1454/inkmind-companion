import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import '../../bot_cards/data/bot_card_models.dart' show EstimateTerms;
import '../../calendar/logic/artist_move.dart';
import 'project_models.dart';

/// What `POST /projects/:id/artist` answered: how many open appointments went with the project, and what the customer heard.
typedef ProjectArtistMove = ({int appointments, CustomerTold told});

/// Everything the projects feature asks the server. Screens never see the generated DTOs.
class ProjectsRepository {
  ProjectsRepository(this._api);
  final InkmindApi _api;

  ProjectsApi get _projects => _api.getProjectsApi();

  /// The leads board: every project the signed-in member may see, newest stage change first, plus the customers who never asked to book.
  Future<ProjectBoard> board() => guard(() async {
    final b = (await _projects.projectsControllerBoard()).data!;
    return ProjectBoard(
      projects: [
        for (final p in b.projects)
          ProjectRow(
            projectId: p.projectId,
            title: p.title,
            stage: p.stage.value,
            stageChangedAt: p.stageChangedAt,
            customerId: p.customerId,
            customerName: p.customerName,
            customerPhone: p.customerPhone,
            source: p.source_,
            conversationId: p.conversationId,
            staffId: p.staffId,
            staffName: p.staffName,
            quoteMin: p.quoteMin,
            quoteMax: p.quoteMax,
            nextAppointmentAt: p.nextAppointmentAt,
            awaitingClose: p.awaitingClose == null
                ? null
                : AwaitingClose(
                    appointmentId: p.awaitingClose!.appointmentId,
                    kind: p.awaitingClose!.kind.value,
                    start: p.awaitingClose!.startTime,
                    sessionNumber: p.awaitingClose!.sessionNumber,
                  ),
            sessionsDone: p.sessionsDone,
            estimatedSessions: p.estimatedSessions,
            lastSessionAt: p.lastSessionAt,
            lostReason: p.lostReason?.value,
            lostNote: p.lostNote,
            due: p.due,
            credit: p.credit,
          ),
      ],
      leads: [
        for (final l in b.leadsWithoutProject)
          LeadRow(customerId: l.customerId, name: l.name, phone: l.phone, source: l.source_, conversationId: l.conversationId, updatedAt: l.updatedAt),
      ],
    );
  });

  Future<ProjectDetail> details(String id) => guard(() async => _detail((await _projects.projectsControllerDetails(id: id)).data!));

  /// The project's money: what was billed, paid, refunded and what is still owed.
  Future<ProjectFinance> finance(String id) => guard(() async {
    final f = (await _api.getPaymentsApi().paymentsControllerFinance(id: id)).data!;
    return ProjectFinance(
      billed: f.balance.billed,
      paid: f.balance.paid,
      refunded: f.balance.refunded,
      due: f.balance.due,
      credit: f.balance.credit,
      depositApplication: f.depositApplication.value,
      appointments: <FinanceAppt>[
        for (final a in f.appointments)
          FinanceAppt(id: a.id, kind: a.kind.value, status: a.status.value, start: a.startTime, finalPrice: a.finalPrice, chargeWaived: a.chargeWaived),
      ]..sort((a, b) => b.start.compareTo(a.start)),
      payments: <FinancePayment>[
        for (final p in f.payments)
          FinancePayment(id: p.id, appointmentId: p.appointmentId, kind: p.kind.value, method: p.method.value, amount: p.amount, status: p.status.value, receivedAt: p.receivedAt),
      ]..sort((a, b) => (b.receivedAt ?? _epoch).compareTo(a.receivedAt ?? _epoch)),
    );
  });

  /// Name, price range and session estimate. The stage stays: editing a quote is not sending it.
  Future<ProjectDetail> update(String id, ProjectEdit edit) => guard(
    () async => _detail(
      (await _projects.projectsControllerUpdate(
        id: id,
        updateProjectDto: UpdateProjectDto(title: edit.title, quoteMin: edit.quoteMin, quoteMax: edit.quoteMax, estimatedSessions: edit.estimatedSessions),
      )).data!,
    ),
  );

  /// Sends the customer the estimate, and the bot goes on to find a time in this project. 409 `whatsapp_window_closed`,
  /// `customer_has_open_request`, `project_has_session` or `customer_has_no_conversation` when it cannot: nothing is saved then.
  Future<void> sendEstimate(String id, EstimateTerms t) => guard(
    () => _projects.projectsControllerSendEstimate(
      id: id,
      sendEstimateDto: SendEstimateDto(priceMin: t.priceMin, priceMax: t.priceMax, durationMinutes: t.durationMinutes, sessions: t.sessions, deposit: t.deposit),
    ),
  );

  /// [reason] is one of the server's lost reasons (`price`, `no_response`...). A future active appointment blocks it (`project_has_active_appointments`).
  Future<ProjectDetail> markLost(String id, {required String reason, String? note}) => guard(
    () async => _detail(
      (await _projects.projectsControllerLost(
        id: id,
        markLostDto: MarkLostDto(reason: MarkLostDtoReasonEnum.values.firstWhere((e) => e.value == reason, orElse: () => MarkLostDtoReasonEnum.other), note: note),
      )).data!,
    ),
  );

  Future<ProjectDetail> complete(String id) => guard(() async => _detail((await _projects.projectsControllerComplete(id: id)).data!));

  /// Undoes "lost" or "completed"; the stage goes back to what the appointments say.
  Future<ProjectDetail> reopen(String id) => guard(() async => _detail((await _projects.projectsControllerReopen(id: id)).data!));

  /// Files an appointment of the same customer under [projectId].
  Future<void> attach(String projectId, String appointmentId) =>
      guard(() async => _projects.projectsControllerAttach(id: projectId, appointmentId: appointmentId));

  /// Hands the project to [staffId]: the bot books its next sessions with them. With [moveAppointments] every open appointment
  /// still ahead goes along, all of them or none (409 `artist_not_available` unless [allowException]); [notifyCustomer] sends
  /// the customer a short message.
  Future<ProjectArtistMove> moveToArtist(
    String id, {
    required String staffId,
    bool moveAppointments = true,
    bool allowException = false,
    bool notifyCustomer = false,
  }) => guard(() async {
    final r = (await _projects.projectArtistControllerMove(
      id: id,
      moveProjectToArtistDto: MoveProjectToArtistDto(
        staffId: staffId,
        moveAppointments: moveAppointments,
        allowException: allowException ? true : null,
        notifyCustomer: notifyCustomer ? true : null,
      ),
    )).data!;
    return (appointments: r.movedAppointmentIds.length, told: CustomerTold.parse(r.customerTold.value));
  });

  /// Moves one appointment into a project of its own. Returns the new project's id.
  Future<String> split(String appointmentId) => guard(() async => (await _projects.projectsControllerSplit(appointmentId: appointmentId)).data!.projectId);
}

final _epoch = DateTime.fromMillisecondsSinceEpoch(0);

ProjectDetail _detail(ProjectDetailsDtoOutput d) => ProjectDetail(
  id: d.id,
  title: d.title,
  stage: d.stage.value,
  stageChangedAt: d.stageChangedAt,
  lostReason: d.lostReason?.value,
  lostNote: d.lostNote,
  quoteMin: d.quoteMin,
  quoteMax: d.quoteMax,
  estimatedSessions: d.estimatedSessions,
  customerId: d.customer.id,
  customerName: d.customer.name,
  customerPhone: d.customer.phone,
  canManage: d.canManage,
  primaryStaffId: d.primaryStaffId,
  // The server lists the project's history oldest first; every list the screen shows runs newest first, so sort here and
  // let the widgets render in the order they are given.
  timeline: <ProjectAppt>[
    for (final a in d.timeline)
      ProjectAppt(
        id: a.id,
        kind: a.kind.value,
        status: a.status.value,
        start: a.startTime,
        sessionNumber: a.projectPosition?.sessionNumber,
        sessionCount: a.projectPosition?.sessionCount ?? 0,
      ),
  ]..sort((a, b) => b.start.compareTo(a.start)),
  otherProjects: [for (final o in d.otherProjects) OtherProject(id: o.id, title: o.title, stage: o.stage.value)],
  attachable: [for (final a in d.attachable) AttachableAppt(id: a.id, kind: a.kind.value, status: a.status.value, start: a.startTime, projectTitle: a.projectTitle)],
  reschedules: <Reschedule>[
    for (final r in d.reschedules)
      Reschedule(appointmentId: r.appointmentId, from: DateTime.tryParse(r.fromStart)?.toLocal(), to: DateTime.tryParse(r.toStart)?.toLocal(), actor: r.actor, at: r.at),
  ]..sort((a, b) => b.at.compareTo(a.at)),
  inspiration: [for (final f in d.files.inspiration) _file(f)],
  receipts: [for (final f in d.files.receipts) _file(f)],
);

ProjectFile _file(ProjectDetailsDtoOutputFilesInspirationInner f) => ProjectFile(
  url: f.url,
  downloadUrl: f.downloadUrl,
  name: f.name,
  mime: f.mime,
  width: f.width,
  height: f.height,
  receivedAt: f.receivedAt?.toLocal(),
  payment: f.payment == null
      ? null
      : ProjectFilePayment(kind: f.payment!.kind.value, status: f.payment!.status.value, amount: f.payment!.amount),
);

final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) => ProjectsRepository(ref.watch(apiClientProvider).api));
