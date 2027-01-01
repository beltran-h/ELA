import SwiftUI

struct LinesView: View {
  @Environment(ProgressStore.self) private var progress
  @State private var query = ""
  @State private var filter = "yours"
  @State private var scene = "all"
  @State private var showKey = false
  @State private var confirmReset = false

  private var entries: [Entry] {
    let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    return Catalog.entries.filter { entry in
      if scene != "all" && entry.scenarioId != scene { return false }
      if filter == "yours" && entry.speaker != .b { return false }
      if filter == "solid" && !progress.isSolid(entry.id) { return false }
      if filter == "weak" && progress.isSolid(entry.id) { return false }
      if needle.isEmpty { return true }
      let blob = "\(entry.text) \(entry.phonetic) \(entry.en)".lowercased()
      return blob.contains(needle)
    }
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 14) {
        Text("Lines")
          .font(.system(size: 40, weight: .semibold, design: .serif))
        Text("Everything is on the phone. Solid means you can say it, not just recognise it.")
          .foregroundStyle(ElaColor.muted)
        TextField("Search Greek, sound, or English", text: $query)
          .textFieldStyle(.plain)
          .padding(.horizontal, 16)
          .frame(minHeight: 48)
          .background(ElaColor.surface, in: RoundedRectangle(cornerRadius: 16))
          .overlay(RoundedRectangle(cornerRadius: 16).stroke(ElaColor.line, lineWidth: 1))
        ScrollView(.horizontal, showsIndicators: false) {
          HStack {
            chip("yours", "What you say")
            chip("weak", "Not solid yet")
            chip("solid", "Solid")
            chip("all", "Whole script")
          }
        }
        Picker("Scene", selection: $scene) {
          Text("All scenes").tag("all")
          Text("Lines you reuse").tag("core")
          ForEach(CurriculumData.scenarios) { scenario in
            Text("\(scenario.rank). \(scenario.title)").tag(scenario.id)
          }
        }
        .pickerStyle(.menu)
        .tint(ElaColor.fg)
        Button(showKey ? "Hide the sound key" : "How to read the sound-spelling") {
          showKey.toggle()
        }
        .font(.system(size: 15, weight: .semibold))
        .foregroundStyle(ElaColor.saffron)
        if showKey {
          VStack(alignment: .leading, spacing: 8) {
            ForEach(CurriculumData.phoneticNotes, id: \.mark) { note in
              Text("\(note.mark) — \(note.means)")
                .font(.subheadline)
            }
          }
          .padding(16)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(ElaColor.surface, in: RoundedRectangle(cornerRadius: 20))
        }
        Text("\(entries.count) lines")
          .font(.subheadline)
          .foregroundStyle(ElaColor.muted)
        ForEach(entries) { entry in
          VStack(alignment: .leading, spacing: 6) {
            HStack {
              Text(entry.speaker == .b ? "YOU" : "THEM")
              Spacer()
              Text(progress.isSolid(entry.id) ? "Solid" : "Learning")
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(ElaColor.inkSoft)
            Text(entry.text)
              .font(.system(size: 26, weight: .semibold, design: .serif))
              .foregroundStyle(ElaColor.ink)
            Text(entry.phonetic).foregroundStyle(ElaColor.inkSoft)
            Text(entry.en).font(.subheadline).foregroundStyle(ElaColor.inkSoft)
            SpeakRow(text: entry.text)
          }
          .padding(16)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(ElaColor.paper, in: RoundedRectangle(cornerRadius: 24))
        }
        if entries.isEmpty {
          Text("Nothing in this filter. Try “What you say”.")
            .foregroundStyle(ElaColor.muted)
        }
        Text("\(CurriculumData.anchors.count) reusable lines sit on top of the scenes: your name, Barcelona, the work, thank you, goodbye.")
          .font(.subheadline)
          .foregroundStyle(ElaColor.muted)
          .padding(.top, 12)
        Button("Reset progress") { confirmReset = true }
          .font(.system(size: 15, weight: .semibold))
          .foregroundStyle(ElaColor.muted)
      }
      .padding(20)
    }
    .background(ElaColor.bg.ignoresSafeArea())
    .confirmationDialog("Clear XP, streak and every line on this phone?", isPresented: $confirmReset, titleVisibility: .visible) {
      Button("Clear progress", role: .destructive) { progress.reset() }
      Button("Keep it", role: .cancel) {}
    }
  }

  private func chip(_ id: String, _ title: String) -> some View {
    Button {
      filter = id
    } label: {
      Text(title)
        .font(.system(size: 15, weight: .semibold))
        .foregroundStyle(filter == id ? ElaColor.saffronInk : ElaColor.fg)
        .padding(.horizontal, 16)
        .frame(minHeight: 44)
        .background(filter == id ? ElaColor.saffron : ElaColor.surface2, in: Capsule())
    }
    .buttonStyle(.plain)
  }
}
