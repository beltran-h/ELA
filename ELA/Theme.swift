import SwiftUI

enum ElaColor {
  static let bg = Color(red: 18 / 255, green: 16 / 255, blue: 14 / 255)
  static let surface = Color(red: 28 / 255, green: 25 / 255, blue: 22 / 255)
  static let surface2 = Color(red: 38 / 255, green: 34 / 255, blue: 28 / 255)
  static let fg = Color(red: 246 / 255, green: 240 / 255, blue: 230 / 255)
  static let muted = Color(red: 168 / 255, green: 155 / 255, blue: 140 / 255)
  static let line = Color(red: 58 / 255, green: 52 / 255, blue: 44 / 255)
  static let paper = Color(red: 243 / 255, green: 238 / 255, blue: 230 / 255)
  static let ink = Color(red: 26 / 255, green: 22 / 255, blue: 18 / 255)
  static let inkSoft = Color(red: 94 / 255, green: 86 / 255, blue: 76 / 255)
  static let saffron = Color(red: 228 / 255, green: 162 / 255, blue: 58 / 255)
  static let saffronInk = Color(red: 42 / 255, green: 28 / 255, blue: 8 / 255)
}

struct SpeakRow: View {
  let text: String
  var onPaper = true
  @Environment(SpeechService.self) private var speech

  var body: some View {
    HStack(spacing: 8) {
      speakButton("Play", slow: false, icon: "speaker.wave.2")
      speakButton("Slower", slow: true, icon: nil)
    }
  }

  private func speakButton(_ title: String, slow: Bool, icon: String?) -> some View {
    Button {
      speech.speak(text, slow: slow)
    } label: {
      HStack(spacing: 6) {
        if let icon { Image(systemName: icon) }
        Text(title)
      }
      .font(.system(size: 15, weight: .semibold))
      .foregroundStyle(onPaper ? ElaColor.ink : ElaColor.fg)
      .padding(.horizontal, 16)
      .frame(minHeight: 44)
      .background(onPaper ? ElaColor.paper.opacity(0.65) : ElaColor.surface2, in: Capsule())
      .overlay(Capsule().stroke(onPaper ? ElaColor.ink.opacity(0.12) : ElaColor.line, lineWidth: 1))
    }
    .buttonStyle(.plain)
    .accessibilityLabel(slow ? "Play Greek slowly" : "Play Greek")
  }
}

struct ElaPrimaryButton: View {
  let title: String
  var enabled = true
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Text(title)
        .font(.system(size: 17, weight: .semibold))
        .foregroundStyle(ElaColor.saffronInk)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(ElaColor.saffron.opacity(enabled ? 1 : 0.4), in: Capsule())
    }
    .buttonStyle(.plain)
    .disabled(!enabled)
  }
}

struct ElaQuietButton: View {
  let title: String
  var enabled = true
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Text(title)
        .font(.system(size: 17, weight: .semibold))
        .foregroundStyle(ElaColor.fg.opacity(enabled ? 1 : 0.4))
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(ElaColor.surface, in: Capsule())
        .overlay(Capsule().stroke(ElaColor.line, lineWidth: 1))
    }
    .buttonStyle(.plain)
    .disabled(!enabled)
  }
}

struct OddsBar: View {
  var fraction: Double
  var body: some View {
    GeometryReader { proxy in
      ZStack(alignment: .leading) {
        Capsule().fill(ElaColor.surface2)
        Capsule().fill(ElaColor.saffron).frame(width: proxy.size.width * min(1, max(0, fraction)))
      }
    }
    .frame(height: 4)
  }
}
