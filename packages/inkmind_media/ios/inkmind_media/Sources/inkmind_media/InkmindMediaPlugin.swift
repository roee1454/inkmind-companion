import Flutter
import Foundation

public class InkmindMediaPlugin: NSObject, FlutterPlugin {
  /// One at a time: a full-size photo or a 4K video takes a lot of memory while it is open.
  private let queue = DispatchQueue(label: "inkmind.media", qos: .userInitiated)

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "inkmind/media", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(InkmindMediaPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any], let path = args["path"] as? String else {
      result(FlutterMethodNotImplemented)
      return
    }
    let source = URL(fileURLWithPath: path)
    let reply = { (made: URL?) -> Void in DispatchQueue.main.async { result(made?.path) } }
    switch call.method {
    case "picture":
      let maxSide = args["maxSide"] as? Int ?? 2560
      let quality = args["quality"] as? Double ?? 0.85
      queue.async { reply(PictureConverter.jpeg(source, maxSide: maxSide, quality: quality)) }
    case "video":
      let maxBytes = args["maxBytes"] as? Int ?? 16 * 1024 * 1024
      queue.async { VideoConverter.mp4(source, maxBytes: maxBytes, done: reply) }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// A free path for a new file, in the folder iOS empties by itself.
  static func temporaryFile(_ ext: String) -> URL {
    FileManager.default.temporaryDirectory.appendingPathComponent("inkmind_\(UUID().uuidString).\(ext)")
  }

  static func size(of file: URL) -> Int {
    (try? file.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
  }
}
