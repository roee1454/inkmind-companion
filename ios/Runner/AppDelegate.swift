import ContactsUI
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let deviceApis = DeviceApis()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "inkmind/device_apis",
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    channel.setMethodCallHandler { [deviceApis] call, result in
      deviceApis.handle(call, result)
    }
  }
}

/// The iOS end of Dart's `device_apis_io.dart`: the icon badge, keeping the screen on, the share sheet and the contact
/// picker. Every call gets exactly one answer, also when the person closes what was opened.
class DeviceApis: NSObject, CNContactPickerDelegate, UIAdaptivePresentationControllerDelegate {
  private var contactResult: FlutterResult?

  func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "setBadge":
      setBadge(call.arguments as? Int ?? 0)
      result(nil)
    case "keepAwake":
      UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
      result(nil)
    case "share":
      let arguments = call.arguments as? [String: Any]
      share(text: arguments?["text"] as? String ?? "", title: arguments?["title"] as? String ?? "", result: result)
    case "pickContact":
      pickContact(result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// The app's own screen. Nil while a system sheet is over it: UIKit would refuse a second one without calling back.
  private var presenter: UIViewController? {
    let windows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    guard let root = windows.first?.rootViewController, root.presentedViewController == nil else { return nil }
    return root
  }

  /// Neither call asks for a permission; without the notification permission iOS ignores them.
  private func setBadge(_ count: Int) {
    if #available(iOS 16.0, *) {
      UNUserNotificationCenter.current().setBadgeCount(count)
    } else {
      UIApplication.shared.applicationIconBadgeNumber = count
    }
  }

  private func share(text: String, title: String, result: @escaping FlutterResult) {
    guard let presenter = presenter, !text.isEmpty else { return result(false) }
    let sheet = UIActivityViewController(activityItems: [SharedText(text, title: title)], applicationActivities: nil)
    // Can be called twice: once when a chosen app was cancelled, and again when the sheet itself closes.
    var answer: FlutterResult? = result
    sheet.completionWithItemsHandler = { _, completed, _, _ in
      answer?(completed)
      answer = nil
    }
    // On an iPad the sheet is a popover and crashes without an anchor: the middle of the screen, with no arrow. Only there:
    // since iOS 26 an iPhone has this controller too, and setting it up changes how the sheet opens.
    if UIDevice.current.userInterfaceIdiom == .pad, let popover = sheet.popoverPresentationController {
      popover.sourceView = presenter.view
      popover.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 1, height: 1)
      popover.permittedArrowDirections = []
    }
    presenter.present(sheet, animated: true)
  }

  // MARK: Contact picker

  /// Runs outside the app, which sees only the contact that was picked, so there is no contacts permission. One number is
  /// taken at once; several open the contact's card, to choose one.
  private func pickContact(_ result: @escaping FlutterResult) {
    guard let presenter = presenter else { return result(nil) }
    answerContact(nil)
    contactResult = result
    let picker = CNContactPickerViewController()
    picker.delegate = self
    picker.displayedPropertyKeys = [CNContactPhoneNumbersKey]
    picker.predicateForEnablingContact = NSPredicate(format: "phoneNumbers.@count > 0")
    picker.predicateForSelectionOfContact = NSPredicate(format: "phoneNumbers.@count == 1")
    picker.predicateForSelectionOfProperty = NSPredicate(format: "key == 'phoneNumbers'")
    // Apple promises `contactPickerDidCancel` for the Cancel button only; this one hears a swipe down.
    picker.presentationController?.delegate = self
    presenter.present(picker, animated: true)
  }

  func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
    answerContact(contact, phone: contact.phoneNumbers.first?.value)
  }

  func contactPicker(_ picker: CNContactPickerViewController, didSelect contactProperty: CNContactProperty) {
    answerContact(contactProperty.contact, phone: contactProperty.value as? CNPhoneNumber)
  }

  func contactPickerDidCancel(_ picker: CNContactPickerViewController) {
    answerContact(nil)
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    answerContact(nil)
  }

  private func answerContact(_ contact: CNContact?, phone: CNPhoneNumber? = nil) {
    guard let result = contactResult else { return }
    contactResult = nil
    guard let contact = contact, let phone = phone else { return result(nil) }
    // Reading a name that the picker did not hand over would crash.
    let hasName = contact.areKeysAvailable([CNContactFormatter.descriptorForRequiredKeys(for: .fullName)])
    let name = hasName ? CNContactFormatter.string(from: contact, style: .fullName) : nil
    result(["name": name ?? "", "phone": phone.stringValue])
  }
}

/// The text to share, with the subject line Mail uses.
private class SharedText: NSObject, UIActivityItemSource {
  private let text: String
  private let title: String

  init(_ text: String, title: String) {
    self.text = text
    self.title = title
  }

  func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
    return text
  }

  func activityViewController(
    _ activityViewController: UIActivityViewController,
    itemForActivityType activityType: UIActivity.ActivityType?
  ) -> Any? {
    return text
  }

  func activityViewController(
    _ activityViewController: UIActivityViewController,
    subjectForActivityType activityType: UIActivity.ActivityType?
  ) -> String {
    return title
  }
}
