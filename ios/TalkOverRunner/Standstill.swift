// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
/// Decides when a walk is at its end.
struct Standstill {
  /// What VoiceOver said last, also when it stayed. `nil` is silence.
  private(set) var heard: String?
  /// Moves in a row that stayed, with the same words.
  private(set) var stays = 0
  /// Moves in a row with the same text, or with none, of which the screen does not show whether VoiceOver moved.
  private(set) var repeats = 0
  private(set) var silent = 0

  init(heard: String?) { self.heard = heard }

  /// Of two elements that go on under the Caption Panel the same part can be seen. So without a whole ring, other words
  /// leave it open whether VoiceOver stayed.
  func checked(_ moved: Bool?, text: String?, ring: Ring?) -> Bool? {
    moved == false && ring == nil && text != heard ? nil : moved
  }

  mutating func add(_ text: String?, moved: Bool?) {
    switch moved {
    case true?:
      (stays, repeats, silent) = (0, 0, 0)
    case false?:
      // Other words: perhaps a second element with the same frame, so start again.
      if text == heard { stays += 1 } else { (stays, repeats, silent) = (1, 0, 0) }
    case nil:
      stays = 0
      repeats = text != nil && text == heard ? repeats + 1 : 0
      silent = text == nil ? silent + 1 : 0
    }
    heard = text
  }

  func end(maxRepeats: Int, maxSilent: Int) -> String? {
    // Twice, because VoiceOver sometimes loses a move.
    if stays == 2 { return "stayed" }
    if repeats == maxRepeats { return "repeat" }
    if silent == maxSilent { return "silent" }
    return nil
  }
}
