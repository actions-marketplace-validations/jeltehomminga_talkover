import XCTest

/// Sees in screenshots where VoiceOver is. The pictures stay in memory: never write one down or attach it to the test.
@MainActor
final class Screen {
  private let statusBar: Double
  private let isDark = XCUIDevice.shared.appearance == .dark
  private var last: Sight

  /// Call this before VoiceOver is on.
  init() throws {
    // The status bar belongs to SpringBoard and not to the app.
    let bar = XCUIApplication(bundleIdentifier: "com.apple.springboard").statusBars.firstMatch
    let frame = bar.exists ? bar.frame : .zero
    statusBar = frame.minY == 0 && frame.height < 100 ? frame.height : 0
    last = Sight(beforeVoiceOver: try Self.picture(isDark: isDark))
  }

  func look() throws -> (moved: Bool?, ring: Ring?) {
    let now = Sight(try Self.picture(isDark: isDark), after: last)
    defer { last = now }
    return (now.moved(since: last, statusBar: statusBar), now.ring)
  }

  private static func picture(isDark: Bool) throws -> Picture {
    // Without the pool every screenshot of the walk stays in memory until the end.
    try autoreleasepool {
      let image = XCUIScreen.main.screenshot().image
      // A turned screen has its pixels in another order: 0 finds no ring.
      let scale = image.imageOrientation == .up ? Int(image.scale) : 0
      guard let pixels = image.cgImage, let picture = Picture(pixels, scale: scale, isDark: isDark) else {
        throw Failure("A screenshot could not be read.")
      }
      return picture
    }
  }
}
