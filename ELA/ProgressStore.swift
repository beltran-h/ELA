import Foundation
import Observation

struct CardProgress: Codable, Equatable {
  var seen: Int
  var correct: Int
  var wrong: Int
  var streak: Int
  var ease: Double
  var interval: Int
  var due: Date

  static func fresh() -> CardProgress {
    CardProgress(seen: 0, correct: 0, wrong: 0, streak: 0, ease: 2.3, interval: 0, due: .distantPast)
  }
}

struct LevelState {
  var name: String
  var next: String?
  var into: Int
  var span: Int
}

private struct ProgressSnapshot: Codable {
  var xp: Int
  var streak: Int
  var lastDay: String?
  var sessions: Int
  var cards: [String: CardProgress]
}

@MainActor
@Observable
final class ProgressStore {
  private static let key = "ela-ios-progress-v1"
  private static let day: TimeInterval = 86_400

  var xp = 0
  var streak = 0
  var lastDay: String?
  var sessions = 0
  var cards: [String: CardProgress] = [:]

  init() { load() }

  func card(_ id: String) -> CardProgress? { cards[id] }

  func isSolid(_ id: String) -> Bool { (cards[id]?.streak ?? 0) >= 2 }

  var solidCount: Int {
    Catalog.learnerEntries.filter { isSolid($0.id) }.count
  }

  var level: LevelState {
    let levels: [(String, Int)] = [
      ("Just landed", 0),
      ("Can say why you’re here", 8),
      ("Backstage", 18),
      ("Holds a conversation", 32),
      ("They come say hi", 46),
      ("Booking the return", 60),
    ]
    let count = solidCount
    var index = 0
    for (offset, level) in levels.enumerated() where count >= level.1 {
      index = offset
    }
    let current = levels[index]
    guard index + 1 < levels.count else {
      return LevelState(name: current.0, next: nil, into: 1, span: 1)
    }
    let upcoming = levels[index + 1]
    let span = upcoming.1 - current.1
    let into = min(span, max(0, count - current.1))
    return LevelState(name: current.0, next: upcoming.0, into: into, span: span)
  }

  func record(id: String, ok: Bool, xpGain: Int) {
    let today = Self.dayStamp()
    if lastDay != today {
      streak = lastDay == Self.dayStamp(adding: -1) ? max(1, streak + 1) : 1
    } else if streak == 0 {
      streak = 1
    }
    lastDay = today
    let previous = cards[id] ?? .fresh()
    if ok {
      let nextStreak = previous.streak + 1
      let nextInterval = nextStreak <= 1 ? 0 : max(1, Int((Double(max(previous.interval, 1)) * previous.ease).rounded()))
      cards[id] = CardProgress(
        seen: previous.seen + 1,
        correct: previous.correct + 1,
        wrong: previous.wrong,
        streak: nextStreak,
        ease: min(2.8, previous.ease + 0.04),
        interval: nextInterval,
        due: nextStreak <= 1
          ? Date().addingTimeInterval(10 * 60)
          : Date().addingTimeInterval(TimeInterval(nextInterval) * Self.day)
      )
      xp += xpGain
    } else {
      cards[id] = CardProgress(
        seen: previous.seen + 1,
        correct: previous.correct,
        wrong: previous.wrong + 1,
        streak: 0,
        ease: max(1.35, previous.ease - 0.18),
        interval: 0,
        due: Date().addingTimeInterval(60)
      )
    }
    save()
  }

  func finishSession() {
    sessions += 1
    save()
  }

  func reset() {
    xp = 0
    streak = 0
    lastDay = nil
    sessions = 0
    cards = [:]
    save()
  }

  private func load() {
    guard let data = UserDefaults.standard.data(forKey: Self.key),
          let snapshot = try? JSONDecoder().decode(ProgressSnapshot.self, from: data) else { return }
    xp = snapshot.xp
    streak = snapshot.streak
    lastDay = snapshot.lastDay
    sessions = snapshot.sessions
    cards = snapshot.cards
  }

  private func save() {
    let snapshot = ProgressSnapshot(xp: xp, streak: streak, lastDay: lastDay, sessions: sessions, cards: cards)
    if let data = try? JSONEncoder().encode(snapshot) {
      UserDefaults.standard.set(data, forKey: Self.key)
    }
  }

  private static func dayStamp(adding days: Int = 0, from date: Date = .now) -> String {
    let shifted = Calendar.current.date(byAdding: .day, value: days, to: date) ?? date
    let parts = Calendar.current.dateComponents([.year, .month, .day], from: shifted)
    return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
  }
}
