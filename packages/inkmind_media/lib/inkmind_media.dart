import 'package:flutter/services.dart';

/// Turns what an iPhone keeps (HEIC pictures, HEVC videos in .mov) into what WhatsApp takes, with the system's own
/// ImageIO and AVFoundation. Each call returns the path of a new temporary file, which the caller deletes, or null when
/// the original should go as it is: it is already fine, or it could not be read.
abstract final class InkmindMedia {
  static const channel = MethodChannel('inkmind/media');

  /// A JPEG with at most [maxSide] pixels on the long side, turned upright and without the place it was taken.
  static Future<String?> picture(String path, {required int maxSide, required double quality}) =>
      channel.invokeMethod<String>('picture', {'path': path, 'maxSide': maxSide, 'quality': quality});

  /// An H.264/AAC MP4 of at most [maxBytes]. Null also when the video is too long to look like anything in that size.
  static Future<String?> video(String path, {required int maxBytes}) => channel.invokeMethod<String>('video', {'path': path, 'maxBytes': maxBytes});
}
