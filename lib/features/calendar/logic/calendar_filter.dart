import '../data/calendar_models.dart';

/// A price range the calendar can be filtered by. An appointment's price is its final price, else the top of its estimate,
/// else the bottom; [none] is an appointment with no price at all.
enum PriceBand {
  none('ללא מחיר'),
  upTo500('עד ₪500'),
  from500('₪500 - ₪1,500'),
  from1500('₪1,500 - ₪3,000'),
  from3000('₪3,000 ומעלה');

  const PriceBand(this.label);
  final String label;

  static PriceBand of(Appointment a) {
    final p = a.finalPrice ?? a.priceMax ?? a.priceMin;
    if (p == null) return none;
    if (p < 500) return upTo500;
    if (p < 1500) return from500;
    if (p < 3000) return from1500;
    return from3000;
  }
}

/// The calendar's filters besides the artist (which lives in the calendar focus). An empty set means "all".
class CalendarFilters {
  const CalendarFilters({this.statuses = const {}, this.prices = const {}, this.projectIds = const {}});
  final Set<ApptStatus> statuses;
  final Set<PriceBand> prices;
  final Set<String> projectIds;

  bool get active => statuses.isNotEmpty || prices.isNotEmpty || projectIds.isNotEmpty;

  bool matches(Appointment a) =>
      (statuses.isEmpty || statuses.contains(a.status)) &&
      (prices.isEmpty || prices.contains(PriceBand.of(a))) &&
      (projectIds.isEmpty || (a.projectId != null && projectIds.contains(a.projectId)));

  /// What the calendar shows: only the matching appointments. Time blocks belong to no status, price or project, so they are
  /// hidden while one of those filters is on.
  CalendarData apply(CalendarData data) => !active
      ? data
      : data.copyWith(appointments: [for (final a in data.appointments) if (matches(a)) a], blocks: const []);

  CalendarFilters copyWith({Set<ApptStatus>? statuses, Set<PriceBand>? prices, Set<String>? projectIds}) =>
      CalendarFilters(statuses: statuses ?? this.statuses, prices: prices ?? this.prices, projectIds: projectIds ?? this.projectIds);
}
