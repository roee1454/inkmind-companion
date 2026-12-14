import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'waitlist_models.dart';

/// The studio's waitlist (`GET /v1/waitlist`). The screens never see the generated DTOs.
class WaitlistRepository {
  WaitlistRepository(this._client);

  final ApiClient _client;

  Future<List<WaitlistEntry>> list() => guard(() async {
    final entries =
        (await _client.api.getWaitlistApi().waitlistControllerList())
            .data!
            .entries;
    return [
      for (final e in entries)
        WaitlistEntry(
          id: e.id,
          customerId: e.customerId,
          place: e.place,
          status: e.status.value == 'offered'
              ? WaitlistStatus.offered
              : WaitlistStatus.watching,
          joinedAt: e.joinedAt,
          customerName: e.customerName,
          customerPhone: e.customerPhone,
          artistName: e.artistName,
          wantedStart: e.wantedStart,
          window: e.window == null
              ? null
              : WaitlistWindow(
                  days: e.window!.days,
                  from: e.window!.from,
                  to: e.window!.to,
                ),
          currentAppointmentStart: e.currentAppointmentStart,
          offeredStart: e.offeredStart,
        ),
    ];
  });
}

final waitlistRepositoryProvider = Provider<WaitlistRepository>(
  (ref) => WaitlistRepository(ref.watch(apiClientProvider)),
);
