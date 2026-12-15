import XCTest

/// Not tests, but the three things `run.sh` can start. xcodebuild can only start test methods.
@MainActor
final class VoiceOverTests: XCTestCase {
  func testWalk() throws {
    try Walk(Parameters())()
  }

  func testAudit() throws {
    try Audit(Parameters())()
  }

  func testTurnOff() throws {
    try XCUIDevice.shared.voiceOverService.disable()
  }
}
