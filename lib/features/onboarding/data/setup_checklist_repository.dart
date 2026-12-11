import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';

/// The items of the studio's setup checklist that the app can tell are done. `wire` is the server's id.
enum SetupItemId {
  whatsapp('whatsapp'),
  depositMethod('deposit_method'),
  googleCalendar('google_calendar'),
  team('team'),
  closures('closures'),
  faq('faq');

  const SetupItemId(this.wire);
  final String wire;
}

/// What the server remembers: items the studio skipped, and whether the whole card was hidden for good.
class ServerChecklist {
  const ServerChecklist({required this.dismissed, required this.cardDismissed});

  final Set<SetupItemId> dismissed;
  final bool cardDismissed;
}

/// The calls behind the setup card. The server only stores what was dismissed; whether an item is done is read from
/// the settings it points at.
class SetupChecklistRepository {
  SetupChecklistRepository(this._api);

  final InkmindApi _api;

  Future<ServerChecklist> checklist() => guard(() async => _read((await _api.getOnboardingApi().onboardingControllerChecklist()).data!));

  Future<ServerChecklist> dismissItem(SetupItemId id) =>
      guard(() async => _read((await _api.getOnboardingApi().onboardingControllerDismissItem(itemId: id.wire)).data!));

  /// Hides the whole card for good, for every member of the studio.
  Future<ServerChecklist> dismissCard() => guard(() async => _read((await _api.getOnboardingApi().onboardingControllerDismissCard()).data!));

  Future<bool> whatsappConfigured() => guard(() async => (await _api.getWhatsappApi().whatsAppStaffControllerStatus()).data!.configured);

  Future<bool> paymentMethodSet() =>
      guard(() async => (await _api.getSettingsApi().policyControllerGet()).data!.paymentInstructions?.trim().isNotEmpty ?? false);

  Future<bool> hasFaq() => guard(() async => (await _api.getFaqApi().faqControllerList()).data!.isNotEmpty);

  Future<bool> hasClosures() => guard(() async => (await _api.getClosuresApi().closuresControllerList()).data!.isNotEmpty);

  static ServerChecklist _read(ChecklistDtoOutput c) => ServerChecklist(
    dismissed: {for (final id in SetupItemId.values) if (c.items[id.wire]?.dismissed ?? false) id},
    cardDismissed: c.cardDismissed,
  );
}

final setupChecklistRepositoryProvider = Provider<SetupChecklistRepository>((ref) => SetupChecklistRepository(ref.watch(apiClientProvider).api));
