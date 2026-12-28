import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    self.title = "ייצוא שיחות"
    // Smaller than this the words and their buttons no longer stand together.
    self.contentMinSize = NSSize(width: 560, height: 520)
    self.setContentSize(NSSize(width: 1040, height: 700))
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
