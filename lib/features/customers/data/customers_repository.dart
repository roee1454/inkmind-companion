import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'customer_models.dart';

/// Everything the customers feature asks the server. Screens never see the generated DTOs.
class CustomersRepository {
  CustomersRepository(this._api);
  final InkmindApi _api;

  CustomersApi get _customers => _api.getCustomersApi();

  /// The customers the signed-in member may see: all for an admin, their own for an artist.
  /// [query] matches name, email or phone (any format). Pass the previous page's `nextCursor` as [cursor].
  Future<CustomerPage> list({String? query, CustomerSort sort = CustomerSort.recent, String? cursor, int limit = 50}) => guard(() async {
    final q = query?.trim();
    final page = (await _customers.customersControllerList(
      q: q == null || q.isEmpty ? null : q,
      sort: sort == CustomerSort.name ? 'name' : 'recent',
      limit: limit,
      cursor: cursor,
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
            createdAt: d.createdAt,
            updatedAt: d.updatedAt,
          ),
      ],
      nextCursor: page.nextCursor,
    );
  });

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

  /// The customer card's projects and money.
  Future<CustomerOverview> overview(String id) => guard(() async {
    final o = (await _customers.customersControllerOverview(id: id)).data!;
    return CustomerOverview(
      conversationId: o.conversationId,
      projects: [
        for (final p in o.projects)
          CustomerProject(
            id: p.projectId,
            title: p.title,
            stage: p.stage.value,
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
      payments: [
        for (final p in o.payments)
          CustomerPayment(
            id: p.id,
            kind: p.kind.value,
            method: p.method.value,
            amount: p.amount,
            status: p.status.value,
            receivedAt: p.receivedAt,
            createdAt: p.createdAt,
            projectTitle: p.projectTitle,
          ),
      ],
      totals: MoneyTotals(paid: o.totals.paid, due: o.totals.due, credit: o.totals.credit, awaitingVerification: o.totals.awaitingVerification),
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
  createdAt: d.createdAt,
  updatedAt: d.updatedAt,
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
  required DateTime createdAt,
  required DateTime updatedAt,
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
  createdAt: createdAt,
  updatedAt: updatedAt,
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
