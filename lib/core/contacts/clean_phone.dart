/// A phone number from an address book, without what is only there for the eye: spaces, dashes, brackets, dots, and the
/// invisible direction marks iOS keeps around a number that was pasted into a contact.
String cleanPhone(String raw) => raw.replaceAll(RegExp(r'[\s\-().\u2010-\u2015\u200e\u200f\u202a-\u202e\u2066-\u2069]'), '');
