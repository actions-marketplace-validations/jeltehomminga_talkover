import XCTest

/// Not tests, but the four things `run.sh` can start. xcodebuild can only start test methods.
@MainActor
final class VoiceOverTests: XCTestCase {
  func testWalk() throws {
    try Walk(Parameters())()
  }

  func testAudit() throws {
    try Audit(Parameters())()
  }

  func testTree() throws {
    try Tree(Parameters())()
  }

  func testTurnOff() throws {
    try XCUIDevice.shared.voiceOverService.disable()
  }
}
