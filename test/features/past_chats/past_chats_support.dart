import 'dart:convert';
import 'dart:typed_data';

/// The file the desktop program saves, with made-up people.
Map<String, Object?> pastFile(List<Map<String, Object?>> chats, {int noNumber = 0}) => {
  'format': 'past-chats',
  'version': 1,
  'exportedAt': '2026-12-28T14:30:00.000Z',
  'source': {'app': 'whatsapp_business', 'platform': 'ios'},
  'skipped': {'groups': 0, 'noNumber': noNumber},
  'chats': chats,
};

Map<String, Object?> fileChat(String phone, List<Map<String, Object?>> messages, {String? name, String? profileName}) => {
  'phone': phone,
  'name': name,
  'profileName': ?profileName,
  'messages': messages,
};

/// One message at 10:00 UTC on [day].
Map<String, Object?> said(String day, String body, {String kind = 'text', bool studio = false}) => {
  'key': 'k-$day-$body',
  'fromStudio': studio,
  'kind': kind,
  'body': body.isEmpty ? null : body,
  'sentAt': '${day}T10:00:00.000Z',
};

Uint8List pastFileBytes(List<Map<String, Object?>> chats, {int noNumber = 0}) => utf8.encode(jsonEncode(pastFile(chats, noNumber: noNumber)));

String dayAgo(int days) => DateTime.now().toUtc().subtract(Duration(days: days)).toIso8601String().substring(0, 10);
