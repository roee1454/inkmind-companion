import ImageIO
import UIKit
import UniformTypeIdentifiers

enum PictureConverter {
  /// A JPEG this small goes as it is, like in the web app.
  private static let smallEnough = 2 * 1024 * 1024

  static func jpeg(_ file: URL, maxSide: Int, quality: Double) -> URL? {
    guard let source = CGImageSourceCreateWithURL(file as CFURL, nil) else { return nil }
    let index = CGImageSourceGetPrimaryImageIndex(source)
    guard let facts = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
      let width = facts[kCGImagePropertyPixelWidth] as? Int,
      let height = facts[kCGImagePropertyPixelHeight] as? Int
    else { return nil }
    let isJpeg = CGImageSourceGetType(source).map { $0 as String } == UTType.jpeg.identifier
    let bytes = InkmindMediaPlugin.size(of: file)
    if isJpeg && max(width, height) <= maxSide && bytes <= smallEnough { return nil }

    // Read straight at the wanted size: a 48 megapixel photo opened whole takes about 200 MB.
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: min(maxSide, max(width, height)),
    ]
    guard let image = CGImageSourceCreateThumbnailAtIndex(source, index, options as CFDictionary) else { return nil }

    // Drawn on white in standard colors: JPEG has no transparency, and WhatsApp takes 8 bits per color only.
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    format.preferredRange = .standard
    let frame = CGRect(x: 0, y: 0, width: image.width, height: image.height)
    let data = UIGraphicsImageRenderer(size: frame.size, format: format).jpegData(withCompressionQuality: CGFloat(quality)) { context in
      UIColor.white.setFill()
      context.fill(frame)
      UIImage(cgImage: image).draw(in: frame)
    }
    if data.isEmpty || (isJpeg && data.count >= bytes) { return nil }
    let made = InkmindMediaPlugin.temporaryFile("jpg")
    do {
      try data.write(to: made)
      return made
    } catch {
      return nil
    }
  }
}
