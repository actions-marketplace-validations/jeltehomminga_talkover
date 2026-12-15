// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
import XCTest

/// Turns the simulator as a person turns a phone. It needs no app, so that it can also turn a simulator back whose app is gone.
@MainActor
struct Turn {
  private static let orientations: [String: UIDeviceOrientation] = ["portrait": .portrait, "landscape": .landscapeLeft]

  private let output: JSONLines
  private let xcode, name: String

  init(_ parameters: Parameters) throws {
    output = JSONLines(path: try parameters.text("OUTPUT"))
    xcode = try parameters.text("XCODE")
    name = try parameters.text("ORIENTATION")
  }

  func callAsFunction() throws {
    try output.write([("type", "start"), ("runner", Run.version), ("xcode", xcode), ("ios", UIDevice.current.systemVersion)])
    guard let orientation = Self.orientations[name] else {
      try output.write([("type", "end"), ("reason", "error"), ("message", "There is no orientation \(name).")])
      return
    }
    let was = XCUIDevice.shared.orientation
    XCUIDevice.shared.orientation = orientation
    try output.write([("type", "end"), ("reason", "done"), ("orientation", name), ("was", Self.name(of: was))])
  }

  /// Both landscape sides are one: a caller turns to one side and back.
  private static func name(of orientation: UIDeviceOrientation) -> String {
    switch orientation {
    case .portrait: "portrait"
    case .landscapeLeft, .landscapeRight: "landscape"
    default: "other"
    }
  }
}
