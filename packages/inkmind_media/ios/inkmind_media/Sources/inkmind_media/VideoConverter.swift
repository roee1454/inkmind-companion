import AVFoundation
import CoreMedia

/// Writes an iPhone video as the MP4 WhatsApp takes: H.264 without B-frames (its Android app does not play them), AAC,
/// the index at the start, and small enough. `AVAssetExportSession` lets us choose neither the profile nor the size.
enum VideoConverter {
  private static let audioBits = 128_000

  static func mp4(_ file: URL, maxBytes: Int, done: @escaping (URL?) -> Void) {
    let asset = AVURLAsset(url: file)
    let pictures = asset.tracks(withMediaType: .video)
    guard let picture = pictures.first else { return done(nil) }
    let sound = asset.tracks(withMediaType: .audio).first
    if isFine(file, picture: picture, sound: sound, maxBytes: maxBytes) { return done(nil) }

    // The size is kept by the bit rate, a little under so that it also holds when the encoder overshoots.
    let seconds = max(asset.duration.seconds, 1)
    guard seconds.isFinite else { return done(nil) }
    let bits = min(5_000_000, Int(Double(maxBytes) * 0.88 * 8 / seconds) - audioBits)
    // Below this a face is a smear; the app then says that the video is too big.
    guard bits >= 500_000 else { return done(nil) }

    // The composition turns the picture upright, and HDR into the standard colors every phone shows.
    let composition = AVMutableVideoComposition(propertiesOf: asset)
    composition.colorPrimaries = AVVideoColorPrimaries_ITU_R_709_2
    composition.colorTransferFunction = AVVideoTransferFunction_ITU_R_709_2
    composition.colorYCbCrMatrix = AVVideoYCbCrMatrix_ITU_R_709_2
    let slowest = CMTime(value: 1, timescale: 30)
    if composition.frameDuration < slowest { composition.frameDuration = slowest }
    let size = composition.renderSize
    let longSide = max(size.width, size.height)
    guard longSide > 0 else { return done(nil) }
    let scale = min(1, (bits >= 1_500_000 ? 1280 : 854) / longSide)

    let made = InkmindMediaPlugin.temporaryFile("mp4")
    guard let reader = try? AVAssetReader(asset: asset), let writer = try? AVAssetWriter(outputURL: made, fileType: .mp4) else { return done(nil) }
    writer.shouldOptimizeForNetworkUse = true

    let frames = AVAssetReaderVideoCompositionOutput(
      videoTracks: pictures,
      videoSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange])
    frames.videoComposition = composition
    let videoSettings: [String: Any] = [
      AVVideoCodecKey: AVVideoCodecType.h264,
      AVVideoWidthKey: even(size.width * scale),
      AVVideoHeightKey: even(size.height * scale),
      AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: bits,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264MainAutoLevel,
        AVVideoAllowFrameReorderingKey: false,
        AVVideoMaxKeyFrameIntervalDurationKey: 2,
      ] as [String: Any],
    ]
    guard writer.canApply(outputSettings: videoSettings, forMediaType: .video) else { return done(nil) }
    var pipes: [(AVAssetReaderOutput, AVAssetWriterInput)] = [(frames, AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings))]

    if let sound {
      let samples = AVAssetReaderTrackOutput(
        track: sound,
        outputSettings: [
          AVFormatIDKey: kAudioFormatLinearPCM,
          AVSampleRateKey: 44_100,
          AVNumberOfChannelsKey: 2,
          AVLinearPCMBitDepthKey: 16,
          AVLinearPCMIsFloatKey: false,
          AVLinearPCMIsBigEndianKey: false,
          AVLinearPCMIsNonInterleaved: false,
        ])
      let audioSettings: [String: Any] = [
        AVFormatIDKey: kAudioFormatMPEG4AAC,
        AVSampleRateKey: 44_100,
        AVNumberOfChannelsKey: 2,
        AVEncoderBitRateKey: audioBits,
      ]
      if writer.canApply(outputSettings: audioSettings, forMediaType: .audio) {
        pipes.append((samples, AVAssetWriterInput(mediaType: .audio, outputSettings: audioSettings)))
      }
    }

    for (output, input) in pipes {
      output.alwaysCopiesSampleData = false
      input.expectsMediaDataInRealTime = false
      guard reader.canAdd(output), writer.canAdd(input) else { return done(nil) }
      reader.add(output)
      writer.add(input)
    }
    guard reader.startReading(), writer.startWriting() else {
      reader.cancelReading()
      return done(nil)
    }
    writer.startSession(atSourceTime: .zero)

    // Both tracks run on one queue, so the ending needs no lock. A failed writer may never ask the other track for more,
    // so the first failure ends it for both, and nothing touches the writer after that.
    let queue = DispatchQueue(label: "inkmind.media.tracks", qos: .userInitiated)
    let tracks = TracksLeft(pipes.count)
    let ended = { (failed: Bool) -> Void in
      tracks.left = failed ? 0 : tracks.left - 1
      guard tracks.left == 0 else { return }
      guard !failed, reader.status == .completed, writer.status == .writing else {
        reader.cancelReading()
        writer.cancelWriting()
        try? FileManager.default.removeItem(at: made)
        return done(nil)
      }
      writer.finishWriting {
        if writer.status == .completed { return done(made) }
        try? FileManager.default.removeItem(at: made)
        done(nil)
      }
    }
    for (output, input) in pipes {
      input.requestMediaDataWhenReady(on: queue) {
        while tracks.left > 0 && input.isReadyForMoreMediaData {
          guard let sample = output.copyNextSampleBuffer() else {
            input.markAsFinished()
            return ended(false)
          }
          if !input.append(sample) { return ended(true) }
        }
      }
    }
  }

  /// Already an MP4 with H.264 and AAC, and small enough: it goes untouched.
  private static func isFine(_ file: URL, picture: AVAssetTrack, sound: AVAssetTrack?, maxBytes: Int) -> Bool {
    InkmindMediaPlugin.size(of: file) <= maxBytes && isMp4(file) && codec(of: picture) == kCMVideoCodecType_H264
      && (sound == nil || codec(of: sound!) == kAudioFormatMPEG4AAC)
  }

  /// By the brand in its first bytes, because the name may lie: Apple's own container starts with "qt".
  private static func isMp4(_ file: URL) -> Bool {
    guard let handle = try? FileHandle(forReadingFrom: file) else { return false }
    defer { try? handle.close() }
    guard let head = try? handle.read(upToCount: 12), head.count == 12 else { return false }
    return head.subdata(in: 4..<8) == Data("ftyp".utf8) && head.subdata(in: 8..<10) != Data("qt".utf8)
  }

  private static func codec(of track: AVAssetTrack) -> FourCharCode? {
    track.formatDescriptions.first.map { CMFormatDescriptionGetMediaSubType($0 as! CMFormatDescription) }
  }

  /// H.264 needs even sides.
  private static func even(_ side: CGFloat) -> Int { max(2, Int(side / 2) * 2) }
}

/// A box, because Swift does not let the blocks that AVFoundation calls share a plain variable.
private final class TracksLeft: @unchecked Sendable {
  var left: Int
  init(_ count: Int) { left = count }
}
