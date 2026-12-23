/// The waitlist routes of the offline (mock) API: the list, and taking an entry off it. State lives for the life of the
/// app, so an entry taken off stays off.
///
/// The seed is `assets/mock/conversations/waitlist.json`. An entry names its day as a count of days from today (`day`)
/// with the hour (`at`) or the hours (`hours`) asked for, so the demo always has people waiting for the coming days.
class WaitlistMock {
  WaitlistMock(this._fresh, this._appointmentStart);

  /// Reads a data file with its `@now-…` times resolved (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  /// When an appointment of the calendar mock starts, so an entry and the calendar say the same.
  final Future<String?> Function(String appointmentId) _appointmentStart;

  List<Map<String, dynamic>>? _entries;

  static String _on(int day, String clock) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + day, int.parse(clock.substring(0, 2)), int.parse(clock.substring(3, 5))).toUtc().toIso8601String();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final seed = ((await _fresh('conversations/waitlist.json') as Map<String, dynamic>)['entries'] as List).cast<Map<String, dynamic>>();
    final out = <Map<String, dynamic>>[];
    for (final s in seed) {
      final day = s['day'] as int;
      final hours = (s['hours'] as List?)?.cast<String>();
      final wanted = _on(day, hours?.first ?? s['at'] as String);
      final appointmentId = s['currentAppointmentId'] as String?;
      out.add({
        'id': s['id'],
        'customerId': s['customerId'],
        'customerName': s['customerName'],
        'customerPhone': s['customerPhone'],
        'conversationId': s['conversationId'],
        'status': s['status'],
        'place': s['place'],
        'artistId': s['artistId'],
        'artistName': s['artistName'],
        'wantedStart': wanted,
        // Hours are asked for on the day itself (BC-105), so the window names that weekday alone.
        'window': hours == null ? null : {'days': [DateTime.parse(wanted).toLocal().weekday % 7], 'from': hours.first, 'to': hours.last},
        'currentAppointmentId': appointmentId,
        'currentAppointmentStart': appointmentId == null ? null : await _appointmentStart(appointmentId),
        'projectId': s['projectId'],
        'projectTitle': s['projectTitle'],
        'offeredStart': s['status'] == 'offered' ? wanted : null,
        'joinedAt': s['joinedAt'],
      });
    }
    return out;
  }

  /// Answers one of the waitlist routes. Throws [WaitlistMockProblem] for an error answer.
  Future<Object?> handle(String name, Map<String, String> params) async {
    final entries = _entries ??= await _load();
    switch (name) {
      case 'waitlist.list':
        return {'entries': entries};
      case 'waitlist.remove':
        final at = entries.indexWhere((e) => e['id'] == params['id']);
        if (at < 0) throw const WaitlistMockProblem('waitlist_entry_not_found');
        entries.removeAt(at);
        return null;
    }
    throw const WaitlistMockProblem('not_implemented');
  }
}

/// An error answer of the waitlist mock: the name of a file under `assets/mock/errors`.
class WaitlistMockProblem implements Exception {
  const WaitlistMockProblem(this.file);
  final String file;
}
