import Cocoa
import FlutterMacOS
import UserNotifications

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    registerNotificationPermission(flutterViewController)

    super.awakeFromNib()
  }

  /// Dart's `notification_permission_io.dart` asks here: "status" reads the permission, "request" opens the system
  /// dialog. Answers are "granted", "undecided" or "blocked".
  private func registerNotificationPermission(_ controller: FlutterViewController) {
    let channel = FlutterMethodChannel(
      name: "inkmind/notification_permission",
      binaryMessenger: controller.engine.binaryMessenger)
    channel.setMethodCallHandler { call, result in
      let center = UNUserNotificationCenter.current()
      func answer(_ status: UNAuthorizationStatus) -> String {
        switch status {
        case .authorized, .provisional: return "granted"
        case .notDetermined: return "undecided"
        default: return "blocked"
        }
      }
      switch call.method {
      case "status":
        center.getNotificationSettings { settings in
          DispatchQueue.main.async { result(answer(settings.authorizationStatus)) }
        }
      case "request":
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
          center.getNotificationSettings { settings in
            DispatchQueue.main.async { result(answer(settings.authorizationStatus)) }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
