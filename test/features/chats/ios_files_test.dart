import 'dart:io';

import 'package:companion/features/chats/logic/attachment_picker.dart';
import 'package:companion/features/chats/logic/pick/ios_files_io.dart';
// file_picker brings it on an iPhone; the test wants its real channel calls.
// ignore: depend_on_referenced_packages
import 'package:file_picker_darwin/file_picker_darwin.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_ios/image_picker_ios.dart';
import 'package:inkmind_media/inkmind_media.dart';

const _heic = [0, 0, 0, 0x18, 0x66, 0x74, 0x79, 0x70, 0x68, 0x65, 0x69, 0x63, 0, 0, 0, 0];
const _mov = [0, 0, 0, 0x14, 0x66, 0x74, 0x79, 0x70, 0x71, 0x74, 0x20, 0x20, 0, 0, 0, 0];
const _jpeg = [0xff, 0xd8, 0xff, 0xe0, 1, 2, 3, 4];

void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const picker = MethodChannel('miguelruivo.flutter.plugins.filepicker');
  late Directory dir;
  late List<MethodCall> opened, converted;

  /// What the native side makes of a file; null leaves the original.
  String? made;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('ios_files');
    opened = [];
    converted = [];
    made = null;
    FilePickerDarwin.registerWith();
    ImagePickerIOS.registerWith();
    messenger.setMockMethodCallHandler(InkmindMedia.channel, (call) async {
      converted.add(call);
      return made;
    });
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(picker, null);
    messenger.setMockMethodCallHandler(InkmindMedia.channel, null);
    dir.deleteSync(recursive: true);
  });

  String file(String name, List<int> bytes) => (File('${dir.path}/$name')..writeAsBytesSync(bytes)).path;

  void picks(List<String> paths) => messenger.setMockMethodCallHandler(picker, (call) async {
    opened.add(call);
    return [
      for (final p in paths) {'path': p, 'name': p.split('/').last},
    ];
  });

  void camera(String method, Object? reply) {
    const codec = StandardMessageCodec();
    messenger.setMockMessageHandler(
      'dev.flutter.pigeon.image_picker_ios.ImagePickerApi.$method',
      (_) async => codec.encodeMessage(reply),
    );
  }

  Future<List<({Uint8List? bytes, int size, String name})>> pick(AttachmentSource source, {int maxBytes = 1000}) =>
      pickIosFiles(source, maxSide: 2560, quality: 0.85, maxBytes: maxBytes);

  test('a HEIC photo from the library arrives as a JPEG with a JPEG name, and leaves no files behind', () async {
    final original = file('IMG_1459.HEIC', _heic);
    made = file('made.jpg', _jpeg);
    picks([original]);
    final got = await pick(AttachmentSource.library);
    expect(opened.single.method, 'media');
    expect((opened.single.arguments as Map)['assetRepresentationMode'], 'current');
    expect(converted.single.method, 'picture');
    expect(converted.single.arguments, {'path': original, 'maxSide': 2560, 'quality': 0.85});
    expect(got.single.name, 'IMG_1459.jpg');
    expect(got.single.bytes, _jpeg);
    expect(dir.listSync(), isEmpty);
  });

  test('a .mov becomes an MP4 of the size WhatsApp takes', () async {
    made = file('made.mp4', _mov);
    picks([file('IMG_2.MOV', _mov)]);
    final got = await pick(AttachmentSource.library);
    expect(converted.single.method, 'video');
    expect((converted.single.arguments as Map)['maxBytes'], 16 * 1024 * 1024);
    expect(got.single.name, 'IMG_2.mp4');
  });

  test('files open the Files browser, and a document goes untouched', () async {
    picks([file('חוזה.pdf', [0x25, 0x50, 0x44, 0x46, 0x2d])]);
    final got = await pick(AttachmentSource.files);
    expect(opened.single.method, 'any');
    expect(converted, isEmpty);
    expect(got.single.name, 'חוזה.pdf');
  });

  test('a file that is still too big comes with its size and without its bytes', () async {
    picks([file('long.mov', [..._mov, ...List.filled(100, 0)])]);
    final got = await pick(AttachmentSource.library, maxBytes: 50);
    expect(got.single.bytes, isNull);
    expect(got.single.size, 116);
  });

  test('a photo taken now gets a plain name; closing the camera picks nothing', () async {
    camera('pickImage', [file('image_picker_0F3A.jpg', _jpeg)]);
    expect((await pick(AttachmentSource.photo)).single.name, 'image.jpg');
    camera('pickVideo', [null]);
    expect(await pick(AttachmentSource.video), isEmpty);
  });

  test('a refused camera says where to allow it', () async {
    camera('pickImage', ['camera_access_denied', 'The user did not allow camera access.', null]);
    await expectLater(
      pick(AttachmentSource.photo),
      throwsA(isA<AttachmentPickError>().having((e) => e.message, 'message', contains('אין גישה למצלמה'))),
    );
  });

  test('photos that would not load are an error, not a cancelled pick', () async {
    messenger.setMockMethodCallHandler(picker, (_) async => throw PlatformException(code: 'load_failed'));
    await expectLater(
      pick(AttachmentSource.library),
      throwsA(isA<AttachmentPickError>().having((e) => e.message, 'message', contains('iCloud'))),
    );
  });
}
