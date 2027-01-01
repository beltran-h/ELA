import Foundation

enum Speaker {
  case a, b
}

struct Piece: Hashable {
  var el: String
  var ph: String
}

struct Line: Identifiable, Hashable {
  var id: String
  var speaker: Speaker
  var en: String
  var intent: String
  var pieces: [Piece]
  var text: String { pieces.map(\.el).joined(separator: " ") }
  var phonetic: String { pieces.map(\.ph).joined(separator: " ") }
}

struct Dialogue: Identifiable, Hashable {
  var id: String
  var title: String
  var lines: [Line]
}

enum ScenarioKind: Hashable {
  case pro, social, flirt, curiosity, tourist
}

struct Scenario: Identifiable, Hashable {
  var id: String
  var rank: Int
  var title: String
  var odds: Int
  var kind: ScenarioKind
  var days: [Int]
  var why: String
  var dialogues: [Dialogue]
}

struct Entry: Identifiable, Hashable {
  var id: String
  var speaker: Speaker
  var en: String
  var intent: String
  var pieces: [Piece]
  var scenarioId: String
  var dialogueId: String
  var index: Int
  var text: String { pieces.map(\.el).joined(separator: " ") }
  var phonetic: String { pieces.map(\.ph).joined(separator: " ") }
}

struct TripDay: Identifiable, Hashable {
  var date: Int
  var city: String
  var title: String
  var note: String
  var id: Int { date }
}

enum Catalog {
  static let entries: [Entry] = {
    let core = CurriculumData.anchors.enumerated().map { index, line in
      Entry(
        id: line.id,
        speaker: line.speaker,
        en: line.en,
        intent: line.intent,
        pieces: line.pieces,
        scenarioId: "core",
        dialogueId: "core",
        index: index
      )
    }
    let scenes = CurriculumData.scenarios.flatMap { scenario in
      scenario.dialogues.flatMap { dialogue in
        dialogue.lines.enumerated().map { index, line in
          Entry(
            id: line.id,
            speaker: line.speaker,
            en: line.en,
            intent: line.intent,
            pieces: line.pieces,
            scenarioId: scenario.id,
            dialogueId: dialogue.id,
            index: index
          )
        }
      }
    }
    return core + scenes
  }()

  static let byId: [String: Entry] = Dictionary(uniqueKeysWithValues: entries.map { ($0.id, $0) })

  static func entry(_ id: String) -> Entry? { byId[id] }

  static func scenario(_ id: String) -> Scenario? {
    CurriculumData.scenarios.first { $0.id == id }
  }

  static var learnerEntries: [Entry] { entries.filter { $0.speaker == .b } }

  static func prompt(for entry: Entry) -> Entry? {
    guard entry.index > 0, entry.scenarioId != "core" else { return nil }
    return entries.first { $0.dialogueId == entry.dialogueId && $0.index == entry.index - 1 }
  }

  static func dialogueLines(_ dialogueId: String) -> [Entry] {
    entries.filter { $0.dialogueId == dialogueId }.sorted { $0.index < $1.index }
  }

  static func sceneTitle(_ scenarioId: String) -> String {
    if scenarioId == "core" { return "Lines you reuse" }
    return scenario(scenarioId)?.title ?? "Scene"
  }

  static func priority(_ rank: Int) -> String {
    if rank <= 6 { return "Most of your time" }
    if rank <= 9 { return "Sometimes" }
    return "Spare time"
  }
}

func normGreek(_ input: String) -> String {
  let lowered = input.lowercased().replacingOccurrences(of: "ς", with: "σ")
  let withoutTone = lowered.decomposedStringWithCanonicalMapping.unicodeScalars.filter { $0.value != 0x0301 }
  let base = String(String.UnicodeScalarView(withoutTone))
  let kept = base.unicodeScalars.filter {
    CharacterSet.letters.contains($0) || CharacterSet.decimalDigits.contains($0) || CharacterSet.whitespaces.contains($0)
  }
  return String(String.UnicodeScalarView(kept))
    .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    .trimmingCharacters(in: .whitespacesAndNewlines)
}

func greekMatch(target: String, heard: String) -> Bool {
  let expected = normGreek(target)
  let said = normGreek(heard)
  if expected.isEmpty || said.isEmpty { return false }
  if said.contains(expected) || expected.contains(said) { return true }
  let words = expected.split(separator: " ").map(String.init).filter { $0.count > 1 }
  if words.isEmpty { return false }
  let hits = words.filter { said.contains($0) }.count
  return Double(hits) / Double(words.count) >= 0.6
}

func shuffled<T>(_ items: [T]) -> [T] {
  var copy = items
  guard copy.count > 1 else { return copy }
  for index in stride(from: copy.count - 1, through: 1, by: -1) {
    copy.swapAt(index, Int.random(in: 0...index))
  }
  return copy
}
