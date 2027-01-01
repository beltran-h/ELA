import Foundation

enum SessionSpec: Equatable {
  case mix(size: Int, focus: [String]?)
  case scene(scenarioId: String, dialogueId: String, mode: SceneDrill)
}

enum SceneDrill: Equatable {
  case run, order
}

enum PracticeTask: Identifiable, Equatable {
  case meaning(id: String, lineId: String, choiceIds: [String], listen: Bool)
  case recall(id: String, lineId: String, bank: [String])
  case cloze(id: String, lineId: String, blank: Int, options: [String])
  case reply(id: String, lineId: String, choiceIds: [String])
  case order(id: String, dialogueId: String, lineIds: [String])
  case shadow(id: String, lineId: String)

  var id: String {
    switch self {
    case .meaning(let id, _, _, _),
         .recall(let id, _, _),
         .cloze(let id, _, _, _),
         .reply(let id, _, _),
         .order(let id, _, _),
         .shadow(let id, _):
      return id
    }
  }

  var lineId: String? {
    switch self {
    case .meaning(_, let lineId, _, _),
         .recall(_, let lineId, _),
         .cloze(_, let lineId, _, _),
         .reply(_, let lineId, _),
         .shadow(_, let lineId):
      return lineId
    case .order:
      return nil
    }
  }
}

enum SessionBuilder {
  private static var sequence = 0

  static func build(_ spec: SessionSpec, cards: [String: CardProgress]) -> [PracticeTask] {
    switch spec {
    case .scene(let scenarioId, let dialogueId, let mode):
      guard let scenario = Catalog.scenario(scenarioId),
            let dialogue = scenario.dialogues.first(where: { $0.id == dialogueId }) else { return [] }
      if mode == .order {
        return [.order(id: tid(), dialogueId: dialogue.id, lineIds: shuffled(dialogue.lines.map(\.id)))]
      }
      return dialogue.lines.enumerated().map { index, line in
        let entry = Entry(
          id: line.id, speaker: line.speaker, en: line.en, intent: line.intent,
          pieces: line.pieces, scenarioId: scenario.id, dialogueId: dialogue.id, index: index
        )
        if line.speaker == .a { return meaningTask(entry, listen: index % 2 == 1) }
        return line.pieces.count >= 2 ? recallTask(entry) : shadowTask(entry)
      }
    case .mix(let size, let focus):
      let focusSet = focus.map { Set($0) }
      let pool = Catalog.entries.map { entry in
        (entry, weight(entry, cards: cards, focus: focusSet))
      }
      var tasks = pickWeighted(pool, count: size).enumerated().map { taskFor($0.element, slot: $0.offset) }
      if !tasks.contains(where: { if case .shadow = $0 { return true }; return false }) {
        let spoken = focusSet == nil
          ? Catalog.learnerEntries.first
          : Catalog.learnerEntries.first { focusSet?.contains($0.id) == true }
        if let spoken { tasks.append(shadowTask(spoken)) }
      }
      if !tasks.contains(where: { if case .recall = $0 { return true }; if case .cloze = $0 { return true }; return false }) {
        let spoken = Catalog.learnerEntries.first {
          $0.pieces.count >= 2 && (focusSet == nil || focusSet?.contains($0.id) == true)
        } ?? CurriculumData.anchors.dropFirst(4).first.flatMap { Catalog.entry($0.id) }
        if let spoken { tasks.insert(recallTask(spoken), at: 0) }
      }
      let cap = max(size, tasks.count > size ? size + 1 : size)
      return Array(tasks.prefix(cap))
    }
  }

  static func remedial(_ entry: Entry) -> PracticeTask {
    entry.speaker == .b && entry.pieces.count >= 2 ? recallTask(entry) : meaningTask(entry, listen: false)
  }

  static func xp(_ task: PracticeTask, verified: Bool = true) -> Int {
    switch task {
    case .meaning(_, _, _, let listen): return listen ? 12 : 10
    case .cloze: return 16
    case .reply: return 18
    case .recall: return 24
    case .order: return 28
    case .shadow: return verified ? 22 : 8
    }
  }

  static func label(_ task: PracticeTask) -> String {
    switch task {
    case .meaning(_, _, _, let listen): return listen ? "Listen" : "What it means"
    case .cloze: return "Missing word"
    case .reply: return "Your reply"
    case .recall: return "Say it from English"
    case .order: return "Rebuild the exchange"
    case .shadow: return "Say it aloud"
    }
  }

  private static func tid() -> String {
    sequence += 1
    return "t\(sequence)"
  }

  private static func weight(_ entry: Entry, cards: [String: CardProgress], focus: Set<String>?) -> Double {
    if let focus, !focus.contains(entry.id) { return 0 }
    let rank = entry.scenarioId == "core" ? 2 : (Catalog.scenario(entry.scenarioId)?.rank ?? 8)
    let base = pow(Double(15 - rank), 1.4)
    let card = cards[entry.id]
    let fresh = card == nil || card?.seen == 0 ? 1.3 : 1.0
    let weak = card == nil || card?.streak == 0 ? 1.45 : 0.38
    let due = card == nil || (card?.due ?? .distantPast) <= .now ? 1.55 : 0.32
    let say = entry.speaker == .b ? 1.75 : 0.62
    let core = entry.scenarioId == "core" ? 1.35 : 1.0
    return base * fresh * weak * due * say * core
  }

  private static func meaningTask(_ line: Entry, listen: Bool) -> PracticeTask {
    let others = shuffled(Catalog.entries.filter { $0.id != line.id && $0.en != line.en }).prefix(2).map(\.id)
    return .meaning(id: tid(), lineId: line.id, choiceIds: shuffled([line.id] + others), listen: listen)
  }

  private static func recallTask(_ line: Entry) -> PracticeTask {
    let pieces = line.pieces.map(\.el)
    let decoys = shuffled(CurriculumData.decoys.filter { !line.text.contains($0) }).prefix(2)
    return .recall(id: tid(), lineId: line.id, bank: shuffled(pieces + decoys))
  }

  private static func clozeTask(_ line: Entry) -> PracticeTask? {
    guard line.pieces.count >= 2 else { return nil }
    var blank = 0
    var best = 0
    for (index, piece) in line.pieces.enumerated() {
      let letters = piece.el.unicodeScalars.filter { CharacterSet.letters.contains($0) }.count
      if letters > best {
        best = letters
        blank = index
      }
    }
    let answer = line.pieces[blank].el
    var options = [answer]
    for candidate in shuffled(Catalog.entries.flatMap { $0.pieces.map(\.el) }) where candidate != answer && candidate.count > 1 && !options.contains(candidate) {
      options.append(candidate)
      if options.count == 4 { break }
    }
    return .cloze(id: tid(), lineId: line.id, blank: blank, options: shuffled(options))
  }

  private static func replyTask(_ line: Entry) -> PracticeTask? {
    guard let prompt = Catalog.prompt(for: line), prompt.speaker == .a else { return nil }
    let picks = shuffled(Catalog.learnerEntries.filter { $0.id != line.id && $0.intent != line.intent }).prefix(2).map(\.id)
    guard picks.count == 2 else { return nil }
    return .reply(id: tid(), lineId: line.id, choiceIds: shuffled([line.id] + picks))
  }

  private static func shadowTask(_ line: Entry) -> PracticeTask {
    .shadow(id: tid(), lineId: line.id)
  }

  private static func taskFor(_ line: Entry, slot: Int) -> PracticeTask {
    if line.speaker == .a { return meaningTask(line, listen: slot % 2 == 0) }
    switch slot % 5 {
    case 0: return recallTask(line)
    case 1: return replyTask(line) ?? recallTask(line)
    case 2: return clozeTask(line) ?? recallTask(line)
    case 3: return shadowTask(line)
    default: return meaningTask(line, listen: false)
    }
  }

  private static func pickWeighted(_ pool: [(Entry, Double)], count: Int) -> [Entry] {
    var items = pool.filter { $0.1 > 0 }
    var chosen: [Entry] = []
    while chosen.count < count && !items.isEmpty {
      let total = items.reduce(0) { $0 + $1.1 }
      if total <= 0 { break }
      var cursor = Double.random(in: 0..<total)
      var index = items.count - 1
      for (offset, item) in items.enumerated() {
        cursor -= item.1
        if cursor <= 0 {
          index = offset
          break
        }
      }
      chosen.append(items[index].0)
      items.remove(at: index)
    }
    return chosen
  }
}
