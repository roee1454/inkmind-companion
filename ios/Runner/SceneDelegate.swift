import Flutter
import UIKit

/// Hands the scene's window to the app delegate too. Under scenes UIKit leaves `AppDelegate.window` nil, and the
/// `passkeys` plugin shows the Face ID sheet over that window: without it the sheet has nothing to stand on and fails.
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    // Flutter first: it takes a window that is already there for an app that builds its own, and moves it.
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    (UIApplication.shared.delegate as? FlutterAppDelegate)?.window = window
  }

  override func sceneDidDisconnect(_ scene: UIScene) {
    super.sceneDidDisconnect(scene)
    (UIApplication.shared.delegate as? FlutterAppDelegate)?.window = nil
  }
}
