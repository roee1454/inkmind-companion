import 'dart:typed_data';

/// On Android the system picker already re-encodes pictures (`compressionQuality`), and on an iPhone they are converted
/// before they are read (`pickIosFiles`), so nothing is left to do here.
Future<Uint8List?> shrinkPicture(Uint8List bytes, String mime, {required int maxSide, required double quality}) async => null;
