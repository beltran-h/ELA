import SwiftUI

struct TonightView: View {
  var practice = false
  @Environment(ProgressStore.self) private var progress
  @Environment(SpeechService.self) private var speech
  @Environment(AppRouter.self) private var router

  private var focus: Scenario {
    let ranked = CurriculumData.scenarios.sorted { $0.rank < $1.rank }
    return ranked.first { scenario in
      let yours = scenario.dialogues.flatMap { $0.lines.filter { $0.speaker == .b } }
      let solid = yours.filter { progress.isSolid($0.id) }.count
      return Double(solid) / Double(max(yours.count, 1)) < 0.5
    } ?? ranked[0]
  }

  private var tonightLine: Line {
    CurriculumData.anchors.first { $0.id == "core-tonight" } ?? CurriculumData.anchors[0]
  }

  var body: some View {
    let level = progress.level
    let ratio = level.next == nil ? 1.0 : Double(level.into) / Double(max(level.span, 1))
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        HStack(alignment: .top) {
          VStack(alignment: .leading, spacing: 6) {
            Text("έλα")
              .font(.system(size: 48, weight: .semibold, design: .serif))
              .foregroundStyle(ElaColor.fg)
            Text(practice ? "A short round. One line at a time." : "Greek for this trip.")
              .foregroundStyle(ElaColor.muted)
          }
          Spacer()
          Text(progress.streak > 0 ? "\(progress.streak)" : "No streak yet")
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(progress.streak > 0 ? ElaColor.saffron : ElaColor.muted)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(ElaColor.surface2, in: Capsule())
        }

        VStack(alignment: .leading, spacing: 8) {
          HStack {
            Text(level.name)
              .font(.system(size: 26, weight: .semibold, design: .serif))
            Spacer()
            Text("\(progress.xp) XP")
              .foregroundStyle(ElaColor.muted)
          }
          OddsBar(fraction: ratio)
          Text("\(progress.solidCount) of your lines are solid\(level.next.map { " · next: \($0)" } ?? ""). \(progress.sessions == 0 ? "Nothing saved but this phone." : "Saved on this phone.")")
            .font(.subheadline)
            .foregroundStyle(ElaColor.muted)
        }
        .padding(16)
        .background(ElaColor.surface, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(ElaColor.line, lineWidth: 1))

        VStack(alignment: .leading, spacing: 12) {
          Text("RANK \(focus.rank) · \(Catalog.priority(focus.rank).uppercased())")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(ElaColor.inkSoft)
          Text(focus.title)
            .font(.system(size: 32, weight: .semibold, design: .serif))
            .foregroundStyle(ElaColor.ink)
          Text("About \(focus.odds) in 100 of these moments become a real conversation.")
            .foregroundStyle(ElaColor.inkSoft)
          Divider().overlay(ElaColor.ink.opacity(0.12))
          Text("Say this without thinking")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(ElaColor.inkSoft)
          Text(tonightLine.text)
            .font(.system(size: 32, weight: .semibold, design: .serif))
            .foregroundStyle(ElaColor.ink)
          Text(tonightLine.phonetic).foregroundStyle(ElaColor.inkSoft)
          Text(tonightLine.en).font(.subheadline).foregroundStyle(ElaColor.inkSoft)
          SpeakRow(text: tonightLine.text, onPaper: true)
          ElaPrimaryButton(title: "Practice the likely ones") {
            router.start(.mix(size: 7, focus: nil))
          }
          Button {
            router.start(.scene(scenarioId: focus.id, dialogueId: focus.dialogues[0].id, mode: .run))
          } label: {
            Text("Run “\(focus.title)”")
              .font(.system(size: 17, weight: .semibold))
              .foregroundStyle(ElaColor.ink)
              .frame(maxWidth: .infinity, minHeight: 48)
              .overlay(Capsule().stroke(ElaColor.ink, lineWidth: 1))
          }
          .buttonStyle(.plain)
        }
        .padding(20)
        .background(ElaColor.paper, in: RoundedRectangle(cornerRadius: 24))

        Text(speech.status == .missing
          ? "No Greek voice installed. On iPhone: Settings → Accessibility → Spoken Content → Voices → Greek. The sound-spelling still works. English is never spoken."
          : "Only Greek is spoken. English stays on the screen.")
          .font(.subheadline)
          .foregroundStyle(ElaColor.muted)

        if practice {
          Text("A round mixes the high-odds scenes: someone walks up, backstage, the promoter, after the show. You translate, rebuild the Greek, pick the natural reply, and say a line out loud. Misses come back.")
            .font(.subheadline)
            .foregroundStyle(ElaColor.muted)
        } else {
          Text("Where the time goes")
            .font(.system(size: 26, weight: .semibold, design: .serif))
          VStack(spacing: 0) {
            ForEach(CurriculumData.scenarios) { scenario in
              Button {
                router.openScene(scenario.id)
              } label: {
                HStack(spacing: 12) {
                  Text("\(scenario.rank)")
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                    .foregroundStyle(ElaColor.saffron)
                    .frame(width: 24)
                  VStack(alignment: .leading, spacing: 2) {
                    Text(scenario.title)
                      .font(.system(size: 17, weight: .semibold))
                      .foregroundStyle(ElaColor.fg)
                      .lineLimit(1)
                    Text(Catalog.priority(scenario.rank))
                      .font(.subheadline)
                      .foregroundStyle(ElaColor.muted)
                  }
                  Spacer()
                  OddsBar(fraction: Double(scenario.odds) / 100)
                    .frame(width: 64)
                }
                .padding(.vertical, 12)
              }
              .buttonStyle(.plain)
              Divider().overlay(ElaColor.line)
            }
          }
          Text("The bars are reasoned odds for this trip, not a promise. Rank 1 is the room.")
            .font(.subheadline)
            .foregroundStyle(ElaColor.muted)
        }
      }
      .padding(20)
    }
    .background(ElaColor.bg.ignoresSafeArea())
  }
}
