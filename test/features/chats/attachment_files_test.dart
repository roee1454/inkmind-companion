import 'dart:typed_data';

import 'package:companion/features/chats/logic/attachment_picker.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _bytes(List<int> head) => Uint8List.fromList([...head, ...List.filled(16, 0)]);

void main() {
  test('a file is typed by its first bytes, not by its name', () {
    expect(sniffMime(_bytes([0xff, 0xd8, 0xff, 0xe1])), 'image/jpeg');
    expect(sniffMime(_bytes([0x89, 0x50, 0x4e, 0x47])), 'image/png');
    expect(sniffMime(_bytes([0x25, 0x50, 0x44, 0x46, 0x2d])), 'application/pdf');
    expect(sniffMime(_bytes([0, 0, 0, 0x18, 0x66, 0x74, 0x79, 0x70, 0x68, 0x65, 0x69, 0x63])), 'image/heic');
    expect(sniffMime(_bytes([0, 0, 0, 0x18, 0x66, 0x74, 0x79, 0x70, 0x69, 0x73, 0x6f, 0x6d])), 'video/mp4');
    expect(sniffMime(_bytes([1, 2, 3])), isNull);
    expect(mimeOfName('חוזה.PDF'), 'application/pdf');
    expect(mimeOfName('notes'), 'application/octet-stream');
  });

  test('a file line reads as its type and size', () {
    expect(fileMeta(name: 'הצעה.pdf', bytes: 182400), 'PDF · 178 KB');
    expect(fileMeta(mime: 'video/mp4', bytes: 3 * 1024 * 1024), 'סרטון · 3.0 MB');
    expect(fileMeta(name: 'file'), 'קובץ');
    expect(fileSize(900), '900 B');
    expect(fileSize(25 * 1024 * 1024), '25 MB');
  });
}
