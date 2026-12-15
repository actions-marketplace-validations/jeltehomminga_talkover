// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
import XCTest

/// Runs Apple's accessibility audit on the screen that is showing and writes a line for every issue, in Apple's words.
@MainActor
struct Audit {
  private static let types: [String: XCUIAccessibilityAuditType] = [
    "contrast": .contrast, "elementDetection": .elementDetection, "hitRegion": .hitRegion,
    "sufficientElementDescription": .sufficientElementDescription, "dynamicType": .dynamicType,
    "textClipped": .textClipped, "trait": .trait,
  ]

  private let run: Run
  private let kinds: [String]

  init(_ parameters: Parameters) throws {
    run = try Run("audit", parameters)
    kinds = try parameters.text("KINDS").components(separatedBy: ",")
  }

  func callAsFunction() throws {
    var issues = 0
    var seconds: [String: Double] = [:]
    try run {
      // VoiceOver's ring would be in the pictures that Apple looks at.
      try run.turnOff()
      for kind in kinds {
        try run.check()
        guard let type = Self.types[kind] else { throw Failure("There is no kind \(kind).") }
        let start = ContinuousClock.now
        // One kind at a time, so that one that fails does not cost the others.
        do {
          try run.app.performAccessibilityAudit(for: type) { issue in
            try run.output.write([
              ("type", "issue"), ("kind", kind), ("summary", issue.compactDescription),
              ("detail", issue.detailedDescription), ("element", issue.element.map(Element.init)),
            ])
            issues += 1
            return true // handled: otherwise the test fails
          }
          seconds[kind] = ((ContinuousClock.now - start) / .seconds(1) * 100).rounded() / 100
        } catch {
          try run.output.write([("type", "error"), ("kind", kind), ("message", error.localizedDescription)])
        }
        // After and not before: an app that went away has no issues either.
        try run.checkFront()
      }
      if seconds.isEmpty { throw Failure("No kind could run.") }
      return seconds.count == kinds.count ? "done" : "incomplete"
    } results: {
      [("issues", issues), ("seconds", seconds)]
    }
  }
}

struct Element: JSONObject {
  /// Apple's names, in the order of the numbers in `XCUIElement.ElementType`, which have no names at run time.
  private static let types = """
    any other application group window sheet drawer alert dialog button radioButton radioGroup checkBox \
    disclosureTriangle popUpButton comboBox menuButton toolbarButton popover keyboard key navigationBar tabBar tabGroup \
    toolbar statusBar table tableRow tableColumn outline outlineRow browser collectionView slider pageIndicator \
    progressIndicator activityIndicator segmentedControl picker pickerWheel switch toggle link image icon searchField \
    scrollView scrollBar staticText textField secureTextField datePicker textView menu menuItem menuBar menuBarItem map \
    webView incrementArrow decrementArrow timeline ratingIndicator valueIndicator splitGroup splitter relevanceIndicator \
    colorWell helpTag matte dockItem ruler rulerMarker grid levelIndicator cell layoutArea layoutItem handle stepper tab \
    touchBar statusItem
    """.components(separatedBy: " ")

  private let type, label, identifier: String?
  private let frame: CGRect?

  @MainActor
  init(_ element: XCUIElement) {
    // Not element.label and so on: those fail the test when the element is gone.
    let snapshot = try? element.snapshot()
    type = snapshot.flatMap { Self.name(of: $0.elementType) }
    label = snapshot?.label
    identifier = snapshot?.identifier
    frame = snapshot.flatMap { Self.frame($0.frame) }
  }

  static func name(of type: XCUIElement.ElementType) -> String? {
    Int(exactly: type.rawValue).flatMap { types.indices.contains($0) ? types[$0] : nil }
  }

  /// JSON has no infinite or missing numbers, and Apple's empty frames do.
  static func frame(_ frame: CGRect) -> CGRect? {
    [frame.minX, frame.minY, frame.width, frame.height].allSatisfy { abs($0) < 1e6 } ? frame : nil
  }

  var fields: [(String, any Encodable)] {
    [("type", type), ("label", label), ("identifier", identifier), ("frame", frame)]
  }
}
