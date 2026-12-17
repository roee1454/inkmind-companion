import '../platform/device_apis.dart';

/// Reads the first contact of a vCard (.vcf) file: its name and its first phone number. This is how a contact reaches the
/// app on an iPhone, where the browser has no contact picker: share the contact from Contacts, save it to Files, pick it
/// here. Null when the file has no phone.
PickedContact? parseVCard(String text) {
  // Lines wrapped by a leading space or tab belong to the line above.
  final lines = text.replaceAll('\r\n', '\n').replaceAll(RegExp(r'\n[ \t]'), '').split('\n');
  String? fn, n, tel;
  for (final line in lines) {
    final colon = line.indexOf(':');
    if (colon < 0) continue;
    // `TEL;TYPE=CELL`, `item1.TEL;type=pref`: the property is the part before the first `;`, without any group prefix.
    final property = line.substring(0, colon).split(';').first.split('.').last.toUpperCase();
    final value = line.substring(colon + 1).trim();
    switch (property) {
      case 'FN':
        fn ??= value;
      case 'N':
        n ??= value;
      case 'TEL':
        tel ??= value;
    }
  }
  final phone = tel?.replaceAll(RegExp(r'[\s\-()]'), '');
  if (phone == null || phone.isEmpty) return null;
  // `N` is `family;given;…`: used only when there is no formatted name.
  final parts = (n ?? '').split(';');
  final fromN = [if (parts.length > 1) parts[1], parts.first].where((p) => p.trim().isNotEmpty).join(' ');
  return (name: (fn != null && fn.isNotEmpty ? fn : fromN).trim(), phone: phone);
}
