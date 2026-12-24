import 'dart:async' show TimeoutException;
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show VoidCallback;

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart' show ImagePickerOptions, ImagePickerPlatform, ImageSource;
import 'package:inkmind_media/inkmind_media.dart';

import '../attachment_picker.dart' show AttachmentPickError, AttachmentSource, mimeOfName, sniffMime;

/// WhatsApp's own limit for a video; a bigger one would go as a file, which it refuses for videos.
const _videoMaxBytes = 16 * 1024 * 1024;

/// A long 4K video takes about a minute. After this the original goes instead, so that the paperclip never stays stuck.
const _videoPatience = Duration(minutes: 4);

/// Opens the iPhone's picker for [source] and makes what was picked ready for WhatsApp: pictures become JPEG of at most
/// [maxSide], videos MP4. [onPreparing] is called once the person has picked. A file still over [maxBytes] comes without
/// its bytes, so that a long video is never read into memory.
Future<List<({Uint8List? bytes, int size, String name})>> pickIosFiles(
  AttachmentSource source, {
  required int maxSide,
  required double quality,
  required int maxBytes,
  VoidCallback? onPreparing,
}) async {
  try {
    final picked = await _open(source, onPreparing);
    if (picked.isEmpty) return const [];
    onPreparing?.call();
    final out = <({Uint8List? bytes, int size, String name})>[];
    // One after another: each may be a full-size photo in memory.
    for (final file in picked) {
      final (:path, :name) = await _prepare(file, maxSide: maxSide, quality: quality);
      final ready = File(path);
      final size = await ready.length();
      out.add((bytes: size <= maxBytes ? await ready.readAsBytes() : null, size: size, name: name));
      await _delete(path);
      if (path != file.path) await _delete(file.path);
    }
    return out;
  } on PlatformException catch (e) {
    // Two picks at once: one of them goes on, and this one says nothing.
    if (e.code == 'multiple_request') return const [];
    throw AttachmentPickError(switch (e.code) {
      'camera_access_denied' => 'אין גישה למצלמה. אפשר לאשר אותה בהגדרות הטלפון, תחת Companion.',
      'camera_access_restricted' => 'המצלמה חסומה בטלפון הזה.',
      'load_failed' => 'לא הצלחנו לטעון את הקבצים. אם הם שמורים ב-iCloud, צריך חיבור לאינטרנט.',
      _ => _failed,
    });
  } on FileSystemException {
    throw const AttachmentPickError(_failed);
  }
}

const _failed = 'לא הצלחנו לצרף את הקובץ. נסו שוב.';

typedef _Picked = ({String path, String name});

Future<List<_Picked>> _open(AttachmentSource source, VoidCallback? onPreparing) async {
  switch (source) {
    case AttachmentSource.photo:
      final photo = await ImagePickerPlatform.instance.getImageFromSource(
        source: ImageSource.camera,
        options: const ImagePickerOptions(requestFullMetadata: false),
      );
      return _taken(photo, 'image.jpg');
    case AttachmentSource.video:
      return _taken(await ImagePickerPlatform.instance.getVideo(source: ImageSource.camera), 'video.mov');
    case AttachmentSource.library || AttachmentSource.files:
      final files = await FilePicker.pickFiles(
        type: source == AttachmentSource.library ? FileType.media : FileType.any,
        // The originals: the system would otherwise convert each one first, and we convert it once, to the right size.
        darwinOptions: const DarwinOptions(assetRepresentationMode: DarwinAssetRepresentationMode.current),
        // Photos kept in iCloud are downloaded after the picker has closed.
        onFileLoading: (status) => status == FilePickerStatus.picking ? onPreparing?.call() : null,
      );
      return [
        for (final f in files)
          if (f.path case final path?) (path: path, name: f.name),
      ];
  }
}

/// The camera's file has a long made-up name; the customer sees a plain one, like the one Safari gives.
List<_Picked> _taken(XFile? file, String name) => [if (file != null) (path: file.path, name: name)];

Future<_Picked> _prepare(_Picked file, {required int maxSide, required double quality}) async {
  final type = await _typeOf(file);
  final picture = _otherPicture.hasMatch(file.name) || (type.startsWith('image/') && type != 'image/gif');
  final made = picture
      ? await InkmindMedia.picture(file.path, maxSide: maxSide, quality: quality)
      : type.startsWith('video/')
      ? await _video(file.path)
      : null;
  if (made == null) return file;
  final dot = file.name.lastIndexOf('.');
  final base = dot > 0 ? file.name.substring(0, dot) : file.name;
  return (path: made, name: '$base.${picture ? 'jpg' : 'mp4'}');
}

/// Pictures iOS can open that [sniffMime] does not know.
final _otherPicture = RegExp(r'\.(dng|tiff?|heif|avif|bmp)$', caseSensitive: false);

Future<String?> _video(String path) async {
  try {
    return await InkmindMedia.video(path, maxBytes: _videoMaxBytes).timeout(_videoPatience);
  } on TimeoutException {
    return null;
  }
}

/// From the first bytes, without reading the rest: a video may be larger than the memory we have.
Future<String> _typeOf(_Picked file) async {
  final head = BytesBuilder(copy: false);
  await File(file.path).openRead(0, 16).forEach(head.add);
  return sniffMime(head.takeBytes()) ?? mimeOfName(file.name);
}

/// The pickers copy each file into the app's temporary folder, which iOS empties only when it needs the room.
Future<void> _delete(String path) async {
  try {
    await File(path).delete();
  } on FileSystemException {
    // iOS clears it later.
  }
}
