import 'pwa_install.dart';

PwaInstall createPwaInstall() => const _NoPwaInstall();

/// Outside the browser there is nothing to install.
class _NoPwaInstall implements PwaInstall {
  const _NoPwaInstall();

  @override
  InstallOffer get offer => InstallOffer.none;

  @override
  InstallPlatform get platform => InstallPlatform.desktop;

  @override
  InstallBrowser get browser => InstallBrowser.other;

  @override
  bool get canPromptNative => false;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<bool> install() async => false;

  @override
  void snooze(Duration duration) {}
}
