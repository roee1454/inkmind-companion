/// What the customer heard after staff handed their appointment, or their project, to another artist: the server's
/// `customerTold`. The move itself stands whatever the answer.
enum CustomerTold {
  sent('sent'),
  notAsked('not_asked'),
  windowClosed('window_closed'),
  noConversation('no_conversation'),
  blocked('blocked'),
  failed('failed');

  const CustomerTold(this.value);
  final String value;

  /// An answer this version does not know (a newer server) is read as "not told", so staff check with the customer.
  static CustomerTold parse(String? v) => values.firstWhere((t) => t.value == v, orElse: () => failed);

  /// Staff asked to tell the customer and nothing went out.
  bool get missed => this != sent && this != notAsked;
}

/// What staff read once the move is done. [done] says what moved ("התור הועבר למאיה"); the rest says whether the customer knows.
String movedMessage(String done, CustomerTold told) => switch (told) {
  CustomerTold.notAsked => done,
  CustomerTold.sent => '$done, והלקוח עודכן',
  CustomerTold.windowClosed => '$done. הלקוח לא עודכן: עברו יותר מ־24 שעות מההודעה האחרונה שלו, והתבנית לא נשלחה.',
  CustomerTold.noConversation => '$done. הלקוח לא עודכן: אין לו שיחה בוואטסאפ.',
  CustomerTold.blocked => '$done. הלקוח לא עודכן: הוא חסום.',
  CustomerTold.failed => '$done. ההודעה ללקוח לא נשלחה, כדאי לכתוב לו.',
};
