import 'package:inkmind_api/inkmind_api.dart';

/// The stretch of time the page looks at: the last days up to now.
enum AnalyticsPeriod {
  days30('30d'),
  days90('90d'),
  days365('365d');

  const AnalyticsPeriod(this.wire);

  /// As the server names it.
  final String wire;
}

/// A source that is no place of its own: nobody said where they came from, or staff typed something else.
const unknownSource = 'unknown';
const otherSource = 'other';

/// A stop that is not a stop yet: the customer waits for the studio, or is still on the way.
const waitingStudioStop = 'waiting_studio';
const inProgressStop = 'in_progress';

/// A stop where the customer left while it was the studio's turn.
const leftWaitingStop = 'left_waiting';

const unspecifiedStyle = 'unspecified';
const otherStyle = 'other';

/// Inquiries from one place, and how many of them became an appointment.
class SourceCount {
  const SourceCount({required this.source, required this.inquiries, required this.booked});

  /// The server's word: `instagram`, `referral`, ... or [unknownSource] / [otherSource].
  final String source;
  final int inquiries;
  final int booked;

  bool get known => source != unknownSource && source != otherSource;
}

class StopCount {
  const StopCount({required this.stop, required this.count});

  /// The server's word for where the customer stands, such as `no_request`.
  final String stop;
  final int count;

  /// False for those who wait for the studio or are still on the way: they have not stopped.
  bool get stopped => stop != waitingStudioStop && stop != inProgressStop;
}

class ArtistCount {
  const ArtistCount({required this.staffId, required this.name, required this.inquiries, required this.booked});

  /// Null when the customer had no preference.
  final String? staffId;
  final String? name;
  final int inquiries;
  final int booked;
}

class StyleCount {
  const StyleCount({required this.style, required this.inquiries});

  /// The server's word, such as `fine_line`, or [unspecifiedStyle].
  final String style;
  final int inquiries;

  /// A style with a name of its own: neither unspecified nor "other".
  bool get named => style != unspecifiedStyle && style != otherStyle;
}

/// What the new customers of a period did: where they came from, how far they got and where they stopped.
class InquiriesReport {
  const InquiriesReport({
    required this.days,
    required this.inquiries,
    required this.asked,
    required this.quoted,
    required this.reserved,
    required this.booked,
    required this.sources,
    required this.bestSource,
    required this.stops,
    required this.artists,
    required this.styles,
  });

  factory InquiriesReport.fromDto(AnalyticsDtoOutput d) => InquiriesReport(
    days: d.period.days,
    inquiries: d.inquiries,
    asked: d.journey.asked,
    quoted: d.journey.quoted,
    reserved: d.journey.reserved,
    booked: d.journey.booked,
    sources: [for (final s in d.sources) SourceCount(source: s.source_.value, inquiries: s.inquiries, booked: s.booked)],
    bestSource: d.bestSource == null
        ? null
        : SourceCount(source: d.bestSource!.source_.value, inquiries: d.bestSource!.inquiries, booked: d.bestSource!.booked),
    stops: [for (final s in d.stops) StopCount(stop: s.stop.value, count: s.count)],
    artists: [
      for (final a in d.artists) ArtistCount(staffId: a.staffId, name: a.name, inquiries: a.inquiries, booked: a.booked),
    ],
    styles: [for (final s in d.styles) StyleCount(style: s.style.value, inquiries: s.inquiries)],
  );

  final int days;

  /// New customers who wrote to the studio in the period.
  final int inquiries;

  /// How far they got. Each is counted on its own: a consultation is booked without a quote.
  final int asked;
  final int quoted;
  final int reserved;
  final int booked;

  /// Most inquiries first; "other" and "unknown" last.
  final List<SourceCount> sources;

  /// The known source that turns most of its inquiries into appointments; null when none has enough inquiries.
  final SourceCount? bestSource;

  /// The stops by size, then those who wait for the studio and those still on the way.
  final List<StopCount> stops;

  /// The inquiries that reached an artist; "any artist" last.
  final List<ArtistCount> artists;

  /// The inquiries that asked to book, by style; unspecified last.
  final List<StyleCount> styles;

  /// Under this many inquiries one customer changes the picture, so the page states facts and draws no conclusion.
  static const enoughInquiries = 5;

  bool get tooFew => inquiries < enoughInquiries;
}

/// A WhatsApp link for one place the studio advertises: whoever opens it writes words the source is read from.
class SourceLink {
  const SourceLink({required this.source, required this.text, required this.url});

  final String source;

  /// The words the link opens the conversation with.
  final String text;

  /// Null when the studio's number could not be read.
  final String? url;
}

class SourceLinks {
  const SourceLinks({required this.phone, required this.links});

  factory SourceLinks.fromDto(SourceLinksDtoOutput d) => SourceLinks(
    phone: d.phone,
    links: [for (final l in d.links) SourceLink(source: l.source_.value, text: l.text, url: l.url)],
  );

  /// The studio's WhatsApp number, digits only; null when it could not be read.
  final String? phone;
  final List<SourceLink> links;
}
