import SwiftUI

struct ScenesView: View {
  @Environment(AppRouter.self) private var router

  var body: some View {
    @Bindable var router = router
    NavigationStack(path: $router.scenePath) {
      ScrollView {
        VStack(alignment: .leading, spacing: 16) {
          Text("Scenes")
            .font(.system(size: 40, weight: .semibold, design: .serif))
          Text("Ordered by how often they turn into a real conversation. Spend the time at the top.")
            .foregroundStyle(ElaColor.muted)
          ForEach(CurriculumData.scenarios) { scenario in
            Button {
              router.scenePath.append(scenario.id)
            } label: {
              SceneCard(scenario: scenario)
            }
            .buttonStyle(.plain)
          }
        }
        .padding(20)
      }
      .background(ElaColor.bg.ignoresSafeArea())
      .navigationDestination(for: String.self) { id in
        SceneDetail(scenarioId: id)
      }
    }
  }
}

private struct SceneCard: View {
  let scenario: Scenario
  @Environment(ProgressStore.self) private var progress

  private var yours: [Line] {
    scenario.dialogues.flatMap { $0.lines.filter { $0.speaker == .b } }
  }

  var body: some View {
    let solid = yours.filter { progress.isSolid($0.id) }.count
    VStack(alignment: .leading, spacing: 8) {
      HStack {
        Text("RANK \(scenario.rank) · \((CurriculumData.kindLabel[scenario.kind] ?? "").uppercased())")
          .font(.system(size: 12, weight: .semibold))
          .foregroundStyle(ElaColor.saffron)
        Spacer()
        Text("\(solid)/\(yours.count) solid")
          .font(.subheadline)
          .foregroundStyle(ElaColor.muted)
      }
      Text(scenario.title)
        .font(.system(size: 26, weight: .semibold, design: .serif))
        .foregroundStyle(ElaColor.fg)
        .multilineTextAlignment(.leading)
      Text("\(Catalog.priority(scenario.rank)) · about \(scenario.odds) in 100")
        .font(.subheadline)
        .foregroundStyle(ElaColor.muted)
      OddsBar(fraction: Double(scenario.odds) / 100)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(16)
    .background(ElaColor.surface, in: RoundedRectangle(cornerRadius: 24))
    .overlay(RoundedRectangle(cornerRadius: 24).stroke(ElaColor.line, lineWidth: 1))
  }
}

struct SceneDetail: View {
  let scenarioId: String
  @Environment(ProgressStore.self) private var progress
  @Environment(AppRouter.self) private var router

  var body: some View {
    let scenario = Catalog.scenario(scenarioId)
    ScrollView {
      if let scenario {
        let yours = scenario.dialogues.flatMap { $0.lines.filter { $0.speaker == .b } }
        let solid = yours.filter { progress.isSolid($0.id) }.count
        let days = CurriculumData.trip.filter { scenario.days.contains($0.date) }
        VStack(alignment: .leading, spacing: 16) {
          Text("RANK \(scenario.rank) · \((CurriculumData.kindLabel[scenario.kind] ?? "").uppercased()) · \(Catalog.priority(scenario.rank).uppercased())")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(ElaColor.saffron)
          Text(scenario.title)
            .font(.system(size: 36, weight: .semibold, design: .serif))
          Text(scenario.why).foregroundStyle(ElaColor.muted)
          Text("About \(scenario.odds) in 100 of these turn into a conversation.\(days.isEmpty ? "" : " Shows up \(days.map { "\($0.date) \($0.city)" }.joined(separator: ", ")).")")
            .font(.subheadline)
            .foregroundStyle(ElaColor.muted)
          Text("\(solid) of \(yours.count) lines you say are solid.")
            .font(.subheadline)
          ForEach(scenario.dialogues) { dialogue in
            Text(dialogue.title.uppercased())
              .font(.system(size: 12, weight: .semibold))
              .foregroundStyle(ElaColor.muted)
            ForEach(dialogue.lines) { line in
              LineBlock(line: line, yours: line.speaker == .b)
            }
            ElaPrimaryButton(title: "Run this version") {
              router.start(.scene(scenarioId: scenario.id, dialogueId: dialogue.id, mode: .run))
            }
            ElaQuietButton(title: "Put the four lines in order") {
              router.start(.scene(scenarioId: scenario.id, dialogueId: dialogue.id, mode: .order))
            }
          }
        }
        .padding(20)
      }
    }
    .background(ElaColor.bg.ignoresSafeArea())
    .navigationBarTitleDisplayMode(.inline)
    .toolbarBackground(ElaColor.bg, for: .navigationBar)
    .toolbarColorScheme(.dark, for: .navigationBar)
  }
}

struct LineBlock: View {
  let line: Line
  var yours: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(yours ? "YOU" : "THEM")
        .font(.system(size: 12, weight: .semibold))
        .foregroundStyle(yours ? ElaColor.inkSoft : ElaColor.muted)
      Text(line.text)
        .font(.system(size: 26, weight: .semibold, design: .serif))
        .foregroundStyle(yours ? ElaColor.ink : ElaColor.fg)
      Text(line.phonetic)
        .foregroundStyle(yours ? ElaColor.inkSoft : ElaColor.muted)
      Text(line.en)
        .font(.subheadline)
        .foregroundStyle(yours ? ElaColor.inkSoft : ElaColor.muted)
      SpeakRow(text: line.text, onPaper: yours)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(16)
    .background(yours ? ElaColor.paper : ElaColor.surface, in: RoundedRectangle(cornerRadius: 24))
    .overlay {
      if !yours {
        RoundedRectangle(cornerRadius: 24).stroke(ElaColor.line, lineWidth: 1)
      }
    }
  }
}
