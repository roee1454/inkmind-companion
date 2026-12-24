import 'dart:convert' show latin1;
import 'dart:io';

/// False when this copy of the iPhone app was signed without Associated Domains, so a passkey is bound to fail: a build
/// installed with a free Apple account, by Xcode or by a sideloading tool.
///
/// The signer leaves its provisioning profile inside the app, and the profile lists what Apple allows this copy, in plain
/// text. A copy from the App Store or TestFlight has no profile, and neither has the simulator: those are taken to work.
Future<bool> hasAssociatedDomains({String? appFolder}) async {
  final folder = appFolder ?? File(Platform.resolvedExecutable).parent.path;
  try {
    final profile = File('$folder/embedded.mobileprovision');
    if (!await profile.exists()) return true;
    return latin1.decode(await profile.readAsBytes()).contains('com.apple.developer.associated-domains');
  } on FileSystemException {
    return true;
  }
}
