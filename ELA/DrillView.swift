import SwiftUI

struct DrillView: View {
  @Environment(\.dismiss) private var dismiss
  @Environment(ProgressStore.self) private var progress
  @Environment(SpeechService.self) private var speech

  @State private var spec: SessionSpec
  @State private var tasks: [PracticeTask] = []
  @State private var index = 0
  @State private var phase: Phase = .ask
  @State private var lastOK = false
  @State private var lastXP = 0
  @State private var correct = 0
  @State private var earned = 0
  @State private var misses: [String] = []
  @State private var requeues = 0
  @State private var ready = false

  init(spec: SessionSpec) {
    _spec = State(initialValue: spec)
  }

  private enum Phase { case ask, feedback, done }

  private var task: PracticeTask? {
    tasks.indices.contains(index) ? tasks[index] : nil
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      if !ready {
        Color.clear
      } else if phase == .done || task == nil && tasks.isEmpty {
        done
      } else if let task {
        header(task)
        ScrollView {
          if phase == .ask {
            AskView(task: task) { ok, xp, lineIds in
              grade(task, ok: ok, xp: xp, lineIds: lineIds)
            }
            .id(task.id)
          } else {
            FeedbackView(task: task, ok: lastOK, xp: lastXP) { next() }
          }
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(ElaColor.bg.ignoresSafeArea())
    .onAppear {
      guard !ready else { return }
      tasks = SessionBuilder.build(spec, cards: progress.cards)
      ready = true
    }
  }

  private var done: some View {
    let unique = Array(Set(misses))
    return VStack(alignment: .leading, spacing: 16) {
      Text("ROUND DONE")
        .font(.system(size: 12, weight: .semibold))
        .foregroundStyle(ElaColor.saffron)
      Text("\(correct)")
        .font(.system(size: 64, weight: .semibold, design: .serif))
        .foregroundStyle(ElaColor.fg)
      Text("/\(max(tasks.count, 1))")
        .font(.system(size: 28, weight: .semibold, design: .serif))
        .foregroundStyle(ElaColor.muted)
      Text("\(earned) XP. \(progress.streak > 0 ? "\(progress.streak)-day streak." : "Streak starts today.")")
        .font(.title3)
      Text(unique.isEmpty
        ? "Nothing missed. The likely lines are getting boring, which is the point."
        : "The ones you missed come back sooner. That’s the whole method.")
        .foregroundStyle(ElaColor.muted)
      ElaPrimaryButton(title: unique.isEmpty ? "Another round" : "Same weak lines") {
        spec = unique.isEmpty ? .mix(size: 7, focus: nil) : .mix(size: 6, focus: unique)
        tasks = SessionBuilder.build(spec, cards: progress.cards)
        index = 0
        correct = 0
        earned = 0
        misses = []
        requeues = 0
        phase = .ask
      }
      ElaQuietButton(title: "Done") { dismiss() }
    }
    .padding(24)
  }

  private func header(_ task: PracticeTask) -> some View {
    HStack(spacing: 12) {
      Button { dismiss() } label: {
        Image(systemName: "xmark")
          .frame(width: 44, height: 44)
          .overlay(Circle().stroke(ElaColor.line, lineWidth: 1))
      }
      .buttonStyle(.plain)
      .accessibilityLabel("Close practice")
      VStack(alignment: .leading, spacing: 8) {
        Text("\(index + 1) of \(tasks.count) · \(SessionBuilder.label(task))")
          .font(.subheadline)
          .foregroundStyle(ElaColor.muted)
        OddsBar(fraction: Double(index) / Double(max(tasks.count, 1)))
      }
    }
    .padding(.horizontal, 20)
    .padding(.top, 16)
  }

  private func grade(_ task: PracticeTask, ok: Bool, xp: Int, lineIds: [String]) {
    let gain = ok ? xp : 0
    for (offset, id) in lineIds.enumerated() {
      progress.record(id: id, ok: ok, xpGain: offset == 0 ? gain : 0)
    }
    if !ok, task.lineId != nil, requeues < 4, let first = lineIds.first, let line = Catalog.entry(first) {
      let extra = SessionBuilder.remedial(line)
      if index + 2 <= tasks.count {
        tasks.insert(extra, at: index + 2)
      } else {
        tasks.append(extra)
      }
      requeues += 1
    }
    if ok { correct += 1 } else { misses.append(contentsOf: lineIds) }
    lastOK = ok
    lastXP = gain
    earned += gain
    phase = .feedback
    if let text = answerText(task) { speech.speak(text) }
  }

  private func next() {
    if index + 1 >= tasks.count {
      progress.finishSession()
      phase = .done
    } else {
      index += 1
      phase = .ask
    }
  }

  private func answerText(_ task: PracticeTask) -> String? {
    switch task {
    case .order(_, let dialogueId, _):
      let lines = Catalog.dialogueLines(dialogueId)
      return lines.map(\.text).joined(separator: ". ")
    default:
      return task.lineId.flatMap { Catalog.entry($0)?.text }
    }
  }
}

private struct AskView: View {
  let task: PracticeTask
  let onGrade: (Bool, Int, [String]) -> Void

  var body: some View {
    Group {
      switch task {
      case .meaning(_, let lineId, let choiceIds, let listen):
        if let line = Catalog.entry(lineId) {
          MeaningAsk(line: line, choiceIds: choiceIds, listen: listen) { choice in
            onGrade(choice == line.id, SessionBuilder.xp(task), [line.id])
          }
        }
      case .recall(_, let lineId, let bank):
        if let line = Catalog.entry(lineId) {
          RecallAsk(line: line, bank: bank) { ok in
            onGrade(ok, SessionBuilder.xp(task), [line.id])
          }
        }
      case .cloze(_, let lineId, let blank, let options):
        if let line = Catalog.entry(lineId) {
          ClozeAsk(line: line, blank: blank, options: options) { ok in
            onGrade(ok, SessionBuilder.xp(task), [line.id])
          }
        }
      case .reply(_, let lineId, let choiceIds):
        if let line = Catalog.entry(lineId) {
          ReplyAsk(line: line, choiceIds: choiceIds) { choice in
            onGrade(choice == line.id, SessionBuilder.xp(task), [line.id])
          }
        }
      case .order(_, let dialogueId, let lineIds):
        OrderAsk(dialogueId: dialogueId, lineIds: lineIds) { ok, ids in
          onGrade(ok, SessionBuilder.xp(task), ids)
        }
      case .shadow(_, let lineId):
        if let line = Catalog.entry(lineId) {
          ShadowAsk(line: line) { ok, verified in
            onGrade(ok, ok ? SessionBuilder.xp(task, verified: verified) : 0, [line.id])
          }
        }
      }
    }
    .padding(20)
  }
}

private struct MeaningAsk: View {
  let line: Entry
  let choiceIds: [String]
  let listen: Bool
  let onCheck: (String) -> Void
  @Environment(SpeechService.self) private var speech
  @State private var choice: String?

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text(Catalog.sceneTitle(line.scenarioId))
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(ElaColor.muted)
      if listen {
        VStack(alignment: .leading, spacing: 12) {
          Text("Listen, then pick the meaning.")
            .font(.system(size: 30, weight: .semibold, design: .serif))
          SpeakRow(text: line.text, onPaper: false)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ElaColor.surface, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(ElaColor.line, lineWidth: 1))
      } else {
        VStack(alignment: .leading, spacing: 10) {
          Text(line.text)
            .font(.system(size: 32, weight: .semibold, design: .serif))
            .foregroundStyle(ElaColor.ink)
          Text(line.phonetic).foregroundStyle(ElaColor.inkSoft)
          SpeakRow(text: line.text)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ElaColor.paper, in: RoundedRectangle(cornerRadius: 24))
      }
      ForEach(choiceIds, id: \.self) { id in
        if let option = Catalog.entry(id) {
          choiceButton(option.en, selected: choice == id) { choice = id }
        }
      }
      ElaPrimaryButton(title: "Check", enabled: choice != nil) {
        if let choice { onCheck(choice) }
      }
    }
    .onAppear { if listen { speech.speak(line.text) } }
  }
}

private struct RecallAsk: View {
  let line: Entry
  let bank: [String]
  let onCheck: (Bool) -> Void
  @State private var picked: [Int] = []

  private var built: String { picked.map { bank[$0] }.joined(separator: " ") }

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text("\(Catalog.sceneTitle(line.scenarioId)) · build the Greek")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(ElaColor.muted)
      Text(line.en).font(.title3)
      Text(picked.isEmpty ? "Tap the pieces in order." : built)
        .font(.system(size: picked.isEmpty ? 17 : 28, weight: .semibold, design: picked.isEmpty ? .default : .serif))
        .foregroundStyle(picked.isEmpty ? ElaColor.inkSoft : ElaColor.ink)
        .frame(maxWidth: .infinity, minHeight: 88, alignment: .topLeading)
        .padding(16)
        .background(ElaColor.paper, in: RoundedRectangle(cornerRadius: 24))
      FlowChips(bank: bank, picked: picked) { index in
        picked.append(index)
      }
      HStack {
        ElaQuietButton(title: "Undo", enabled: !picked.isEmpty) {
          if !picked.isEmpty { picked.removeLast() }
        }
        ElaPrimaryButton(title: "Check", enabled: !picked.isEmpty) {
          onCheck(normGreek(built) == normGreek(line.text))
        }
      }
    }
  }
}

private struct ClozeAsk: View {
  let line: Entry
  let blank: Int
  let options: [String]
  let onCheck: (Bool) -> Void
  @State private var choice: String?

  private var shown: String {
    line.pieces.enumerated().map { index, piece in index == blank ? "____" : piece.el }.joined(separator: " ")
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text(Catalog.sceneTitle(line.scenarioId))
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(ElaColor.muted)
      Text(line.en).foregroundStyle(ElaColor.muted)
      Text(shown)
        .font(.system(size: 32, weight: .semibold, design: .serif))
        .foregroundStyle(ElaColor.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(ElaColor.paper, in: RoundedRectangle(cornerRadius: 24))
      ForEach(Array(options.enumerated()), id: \.offset) { _, option in
        choiceButton(option, selected: choice == option, greek: true) { choice = option }
      }
      ElaPrimaryButton(title: "Check", enabled: choice != nil) {
        if let choice { onCheck(choice == line.pieces[blank].el) }
      }
    }
  }
}

private struct ReplyAsk: View {
  let line: Entry
  let choiceIds: [String]
  let onCheck: (String) -> Void
  @State private var choice: String?
  private var prompt: Entry? { Catalog.prompt(for: line) }

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text("\(Catalog.sceneTitle(line.scenarioId)) · most natural reply")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(ElaColor.muted)
      if let prompt {
        VStack(alignment: .leading, spacing: 8) {
          Text("THEM")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(ElaColor.muted)
          Text(prompt.text)
            .font(.system(size: 26, weight: .semibold, design: .serif))
          Text(prompt.en).font(.subheadline).foregroundStyle(ElaColor.muted)
          SpeakRow(text: prompt.text, onPaper: false)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ElaColor.surface, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(ElaColor.line, lineWidth: 1))
      }
      ForEach(choiceIds, id: \.self) { id in
        if let option = Catalog.entry(id) {
          Button { choice = id } label: {
            VStack(alignment: .leading, spacing: 4) {
              Text(option.text)
                .font(.system(size: 22, weight: .semibold, design: .serif))
              Text(option.phonetic).font(.subheadline)
            }
            .foregroundStyle(choice == id ? ElaColor.saffronInk : ElaColor.fg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(choice == id ? ElaColor.saffron : ElaColor.surface, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(choice == id ? ElaColor.saffron : ElaColor.line, lineWidth: 1))
          }
          .buttonStyle(.plain)
        }
      }
      ElaPrimaryButton(title: "Check", enabled: choice != nil) {
        if let choice { onCheck(choice) }
      }
    }
  }
}

private struct ShadowAsk: View {
  let line: Entry
  let onCheck: (Bool, Bool) -> Void
  @Environment(SpeechService.self) private var speech
  @State private var heard: String?

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text("\(Catalog.sceneTitle(line.scenarioId)) · say it, don’t just tap it")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(ElaColor.muted)
      VStack(alignment: .leading, spacing: 8) {
        Text(line.text)
          .font(.system(size: 32, weight: .semibold, design: .serif))
          .foregroundStyle(ElaColor.ink)
        Text(line.phonetic).foregroundStyle(ElaColor.inkSoft)
        Text(line.en).font(.subheadline).foregroundStyle(ElaColor.inkSoft)
        SpeakRow(text: line.text)
      }
      .padding(20)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(ElaColor.paper, in: RoundedRectangle(cornerRadius: 24))
      if speech.status == .missing {
        Text("Greek voice isn’t installed, so follow the sound-spelling.")
          .font(.subheadline)
          .foregroundStyle(ElaColor.muted)
      }
      if speech.canRecognize {
        ElaPrimaryButton(title: speech.isListening ? "Listening…" : "Check my Greek", enabled: !speech.isListening) {
          Task {
            let result = await speech.listen()
            if let result, greekMatch(target: line.text, heard: result) {
              onCheck(true, true)
            } else {
              heard = result ?? ""
            }
          }
        }
      }
      ElaQuietButton(title: "I said it") { onCheck(true, false) }
      Button("I couldn’t say it") { onCheck(false, false) }
        .font(.system(size: 15, weight: .semibold))
        .foregroundStyle(ElaColor.muted)
        .frame(minHeight: 44)
      if heard == "" {
        Text("Didn’t catch that. Try again, or mark it as said.")
          .font(.subheadline)
          .foregroundStyle(ElaColor.muted)
      } else if let heard, !heard.isEmpty {
        Text("Heard: \(heard). Not close enough yet.")
          .font(.subheadline)
          .foregroundStyle(ElaColor.muted)
      }
    }
    .onAppear { speech.speak(line.text) }
  }
}

private struct OrderAsk: View {
  let dialogueId: String
  let lineIds: [String]
  let onCheck: (Bool, [String]) -> Void
  @State private var bank: [String]
  @State private var picked: [String] = []

  init(dialogueId: String, lineIds: [String], onCheck: @escaping (Bool, [String]) -> Void) {
    self.dialogueId = dialogueId
    self.lineIds = lineIds
    self.onCheck = onCheck
    _bank = State(initialValue: shuffled(lineIds))
  }

  private var correct: [Entry] { Catalog.dialogueLines(dialogueId) }

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text("\(correct.first.map { Catalog.sceneTitle($0.scenarioId) } ?? "Scene") · the exchange, in order")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(ElaColor.muted)
      ForEach(Array(picked.enumerated()), id: \.element) { offset, id in
        if let line = Catalog.entry(id) {
          Button {
            picked.removeAll { $0 == id }
          } label: {
            HStack(alignment: .top, spacing: 10) {
              Text("\(offset + 1)")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(ElaColor.inkSoft)
              Text(line.text)
                .font(.system(size: 20, weight: .semibold, design: .serif))
                .foregroundStyle(ElaColor.ink)
                .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(ElaColor.paper, in: RoundedRectangle(cornerRadius: 18))
          }
          .buttonStyle(.plain)
        }
      }
      ForEach(bank, id: \.self) { id in
        if !picked.contains(id), let line = Catalog.entry(id) {
          Button { picked.append(id) } label: {
            VStack(alignment: .leading, spacing: 4) {
              Text(line.text)
                .font(.system(size: 20, weight: .semibold, design: .serif))
              Text(line.en).font(.subheadline).foregroundStyle(ElaColor.muted)
            }
            .foregroundStyle(ElaColor.fg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(ElaColor.surface, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(ElaColor.line, lineWidth: 1))
          }
          .buttonStyle(.plain)
        }
      }
      ElaPrimaryButton(title: "Check", enabled: picked.count == correct.count) {
        let ok = picked.count == correct.count && zip(picked, correct).allSatisfy { $0.0 == $0.1.id }
        onCheck(ok, correct.map(\.id))
      }
    }
  }
}

private struct FeedbackView: View {
  let task: PracticeTask
  let ok: Bool
  let xp: Int
  let onNext: () -> Void

  private var lines: [Entry] {
    if case .order(_, let dialogueId, _) = task {
      return Catalog.dialogueLines(dialogueId)
    }
    if let id = task.lineId, let line = Catalog.entry(id) { return [line] }
    return []
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text(ok ? "That’s the one." : "Not yet.")
        .font(.system(size: 40, weight: .semibold, design: .serif))
      Text(xp > 0 ? "+\(xp) XP" : "No XP. It comes back sooner.")
        .foregroundStyle(ElaColor.muted)
      if case .shadow = task, ok, xp < 20 {
        Text("Counted as said — this phone didn’t verify the Greek.")
          .font(.subheadline)
          .foregroundStyle(ElaColor.muted)
      }
      ForEach(lines) { line in
        LineBlock(line: Line(id: line.id, speaker: line.speaker, en: line.en, intent: line.intent, pieces: line.pieces), yours: true)
      }
      ElaPrimaryButton(title: "Next", action: onNext)
    }
    .padding(20)
  }
}

private struct FlowChips: View {
  let bank: [String]
  let picked: [Int]
  let onTap: (Int) -> Void

  var body: some View {
    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], alignment: .leading, spacing: 8) {
      ForEach(Array(bank.enumerated()), id: \.offset) { index, piece in
        Button { onTap(index) } label: {
          Text(piece)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(ElaColor.fg)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(ElaColor.surface, in: Capsule())
            .overlay(Capsule().stroke(ElaColor.line, lineWidth: 1))
            .opacity(picked.contains(index) ? 0.3 : 1)
        }
        .buttonStyle(.plain)
        .disabled(picked.contains(index))
      }
    }
  }
}

@ViewBuilder
private func choiceButton(_ title: String, selected: Bool, greek: Bool = false, action: @escaping () -> Void) -> some View {
  Button(action: action) {
    Text(title)
      .font(greek ? .system(size: 22, weight: .semibold, design: .serif) : .system(size: 17, weight: .semibold))
      .foregroundStyle(selected ? ElaColor.saffronInk : ElaColor.fg)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, 16)
      .frame(minHeight: 48)
      .background(selected ? ElaColor.saffron : ElaColor.surface, in: RoundedRectangle(cornerRadius: 16))
      .overlay(RoundedRectangle(cornerRadius: 16).stroke(selected ? ElaColor.saffron : ElaColor.line, lineWidth: 1))
  }
  .buttonStyle(.plain)
}
