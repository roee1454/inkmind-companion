import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import '../logic/health_answers.dart';
import 'customer_models.dart';

/// Everything the customers feature asks the server. Screens never see the generated DTOs.
class CustomersRepository {
  CustomersRepository(this._api);
  final InkmindApi _api;

  CustomersApi get _customers => _api.getCustomersApi();

  /// The customers the signed-in member may see: all for an admin, their own for an artist.
  /// [query] matches name, email or phone (any format). Pass the previous page's `nextCursor` as [cursor].
  /// [blacklisted] keeps only the customers on the studio's blacklist, the newest mark first.
  Future<CustomerPage> list({String? query, CustomerSort sort = CustomerSort.recent, String? cursor, int limit = 50, bool blacklisted = false}) => guard(() async {
    final q = query?.trim();
    final page = (await _customers.customersControllerList(
      q: q == null || q.isEmpty ? null : q,
      sort: sort == CustomerSort.name ? 'name' : 'recent',
      limit: limit,
      cursor: cursor,
      blacklisted: blacklisted ? 'true' : null,
    )).data!;
    return CustomerPage(
      items: [
        for (final d in page.items)
          _build(
            id: d.id,
            name: d.name,
            phone: d.phone,
            email: d.email,
            source: d.source_,
            isVip: d.isVip,
            chatId: d.chatId,
            lifecycle: d.lifecycle.value,
            healthSigned: d.healthDeclarationSigned,
            healthDate: d.healthDeclarationDate,
            allergies: d.allergies,
            medicalNotes: d.medicalNotes,
            healthUrl: d.healthDeclarationUrl,
            healthAnswers: d.healthDeclarationAnswers,
            createdAt: d.createdAt,
            updatedAt: d.updatedAt,
            blacklist: _blacklistOf(d.blacklist),
          ),
      ],
      nextCursor: page.nextCursor,
    );
  });

  /// Every customer on the blacklist that the signed-in member may see. The list is short by nature; [maxPages] only
  /// keeps a broken answer from looping.
  Future<List<Customer>> blacklisted({int maxPages = 10}) async {
    final all = <Customer>[];
    String? cursor;
    for (var i = 0; i < maxPages; i++) {
      final page = await list(blacklisted: true, cursor: cursor, limit: 100);
      all.addAll(page.items);
      cursor = page.nextCursor;
      if (cursor == null) break;
    }
    return all;
  }

  /// Puts the customer on the blacklist, or changes why they are on it. "Other" needs a note (`blacklist_note_required`).
  Future<Customer> blacklist(String id, {required BlacklistReason reason, String? note}) => guard(
    () async => _fromDto(
      (await _customers.customersControllerBlacklist(
        id: id,
        blacklistCustomerDto: BlacklistCustomerDto(
          reason: BlacklistCustomerDtoReasonEnum.values.firstWhere((r) => r.value == reason.wire),
          note: _blankToNull(note ?? ''),
        ),
      )).data!,
    ),
  );

  /// Takes the customer off the blacklist. Doing it twice is not an error.
  Future<Customer> unblacklist(String id) => guard(() async => _fromDto((await _customers.customersControllerUnblacklist(id: id)).data!));

  Future<Customer> get(String id) => guard(() async => _fromDto((await _customers.customersControllerGet(id: id)).data!));

  /// Only the phone is required. A phone that already belongs to someone is `phone_taken`.
  Future<Customer> create(CustomerDraft draft) => guard(
    () async => _fromDto(
      (await _customers.customersControllerCreate(
        createCustomerDto: CreateCustomerDto(
          phone: draft.phone.trim(),
          name: _blankToNull(draft.name),
          email: _blankToNull(draft.email),
          source_: _blankToNull(draft.source),
          isVip: draft.isVip,
        ),
      )).data!,
    ),
  );

  /// Sends every field of the form; empty text clears a field on the server.
  Future<Customer> update(String id, CustomerDraft draft) => guard(
    () async => _fromDto(
      (await _customers.customersControllerUpdate(
        id: id,
        updateCustomerDto: UpdateCustomerDto(
          phone: draft.phone.trim(),
          name: draft.name.trim(),
          email: draft.email.trim(),
          source_: draft.source.trim(),
          isVip: draft.isVip,
        ),
      )).data!,
    ),
  );

  /// The customer card's projects and money. The server's overview route is parked (BC-022), so it takes the
  /// customer's projects from the board and each project's payments and balance from its finance view.
  Future<CustomerOverview> overview(String id) => guard(() async {
    final board = (await _api.getProjectsApi().projectsControllerBoard()).data!;
    final mine = board.projects.where((p) => p.customerId == id).toList();
    final finances = await Future.wait([for (final p in mine) _api.getPaymentsApi().paymentsControllerFinance(id: p.projectId).then((r) => r.data!)]);
    var paid = 0, due = 0, credit = 0, awaiting = 0;
    final payments = <CustomerPayment>[];
    for (var i = 0; i < mine.length; i++) {
      final f = finances[i];
      paid += f.balance.paid;
      due += f.balance.due;
      credit += f.balance.credit;
      for (final x in f.payments) {
        if (x.status.value == 'pending_verification') awaiting += x.amount;
        payments.add(
          CustomerPayment(
            id: x.id,
            kind: x.kind.value,
            method: x.method.value,
            amount: x.amount,
            status: x.status.value,
            receivedAt: x.receivedAt,
            createdAt: x.receivedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            projectId: mine[i].projectId,
            projectTitle: mine[i].title,
          ),
        );
      }
    }
    payments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return CustomerOverview(
      conversationId: mine.map((p) => p.conversationId).whereType<String>().firstOrNull,
      projects: [
        for (final p in mine)
          CustomerProject(
            id: p.projectId,
            title: p.title,
            stage: p.stage.value,
            staffId: p.staffId,
            staffName: p.staffName,
            sessionsDone: p.sessionsDone,
            estimatedSessions: p.estimatedSessions,
            quoteMin: p.quoteMin,
            quoteMax: p.quoteMax,
            nextAppointmentAt: p.nextAppointmentAt,
            lastSessionAt: p.lastSessionAt,
            lostReason: p.lostReason?.value,
            due: p.due,
            credit: p.credit,
          ),
      ],
      payments: payments,
      totals: MoneyTotals(paid: paid, due: due, credit: credit, awaitingVerification: awaiting),
    );
  });
}

String? _blankToNull(String s) => s.trim().isEmpty ? null : s.trim();

Customer _fromDto(CustomerDtoOutput d) => _build(
  id: d.id,
  name: d.name,
  phone: d.phone,
  email: d.email,
  source: d.source_,
  isVip: d.isVip,
  chatId: d.chatId,
  lifecycle: d.lifecycle.value,
  healthSigned: d.healthDeclarationSigned,
  healthDate: d.healthDeclarationDate,
  allergies: d.allergies,
  medicalNotes: d.medicalNotes,
  healthUrl: d.healthDeclarationUrl,
  healthAnswers: d.healthDeclarationAnswers,
  createdAt: d.createdAt,
  updatedAt: d.updatedAt,
  blacklist: _blacklistOf(d.blacklist),
);

CustomerBlacklist? _blacklistOf(CustomerDtoOutputBlacklist? b) => b == null
    ? null
    : CustomerBlacklist(
        reason: BlacklistReason.fromWire(b.reason.value),
        note: b.note,
        since: b.since,
        byBot: b.by == CustomerDtoOutputBlacklistByEnum.bot,
        staffName: b.staffName,
      );

Customer _build({
  required String id,
  required String? name,
  required String phone,
  required String? email,
  required String? source,
  required bool isVip,
  required String? chatId,
  required String lifecycle,
  required bool healthSigned,
  required DateTime? healthDate,
  required String? allergies,
  required String? medicalNotes,
  required String? healthUrl,
  required Map<String, Object?>? healthAnswers,
  required DateTime createdAt,
  required DateTime updatedAt,
  CustomerBlacklist? blacklist,
}) => Customer(
  id: id,
  name: name,
  phone: phone,
  email: email,
  source: source,
  isVip: isVip,
  chatId: chatId,
  lifecycle: _lifecycleOf(lifecycle),
  healthSigned: healthSigned,
  healthDate: healthDate,
  allergies: allergies,
  medicalNotes: medicalNotes,
  healthUrl: healthUrl,
  healthAnswers: healthAnswersOf(healthAnswers),
  createdAt: createdAt,
  updatedAt: updatedAt,
  blacklist: blacklist,
);

/// An unknown value from a newer server is shown as the earliest stage.
Lifecycle _lifecycleOf(String s) => switch (s) {
  'prospect' => Lifecycle.prospect,
  'client' => Lifecycle.client,
  'returning' => Lifecycle.returning,
  'dormant' => Lifecycle.dormant,
  _ => Lifecycle.lead,
};

final customersRepositoryProvider = Provider<CustomersRepository>((ref) => CustomersRepository(ref.watch(apiClientProvider).api));
