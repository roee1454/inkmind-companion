import 'dart:convert';
import 'dart:io';

import '../config/firebase_config.dart';

/// Whether pushes can reach this copy of the iPhone app at all: it was built with a Firebase project and signed by a team
/// that has push. False on every other system.
final bool applePushPossible =
    Platform.isIOS && FirebaseConfig.fromEnvironment.isUsable && signedForPush(File('${File(Platform.resolvedExecutable).parent.path}/embedded.mobileprovision'));

/// Reads the signature's [profile], which lists what the signing account may do; a free Apple account has no push. Read
/// here because Firebase's plugin does not tell the app when Apple refuses a token. There is no profile in an app from the
/// App Store or TestFlight, which only take a paid team.
bool signedForPush(File profile) {
  try {
    if (!profile.existsSync()) return true;
    // A signed envelope around a readable property list.
    return latin1.decode(profile.readAsBytesSync()).contains('<key>aps-environment</key>');
  } on FileSystemException {
    return true;
  }
}
