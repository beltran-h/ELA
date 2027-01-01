import SwiftUI

@MainActor
@Observable
final class AppRouter {
  var tab = 0
  var scenePath: [String] = []
  var session: ActiveSession?

  func start(_ spec: SessionSpec) {
    session = ActiveSession(spec: spec)
  }

  func openScene(_ id: String) {
    tab = 2
    scenePath = [id]
  }
}

struct ActiveSession: Identifiable {
  let id = UUID()
  let spec: SessionSpec
}

@main
struct ELAApp: App {
  @State private var progress = ProgressStore()
  @State private var speech = SpeechService()
  @State private var router = AppRouter()

  var body: some Scene {
    WindowGroup {
      RootView()
        .environment(progress)
        .environment(speech)
        .environment(router)
        .preferredColorScheme(.dark)
        .tint(ElaColor.saffron)
        .onAppear { speech.prepare() }
    }
  }
}

struct RootView: View {
  @Environment(AppRouter.self) private var router

  var body: some View {
    @Bindable var router = router
    TabView(selection: $router.tab) {
      TonightView()
        .tabItem { Label("Tonight", systemImage: "house") }
        .tag(0)
      TonightView(practice: true)
        .tabItem { Label("Practice", systemImage: "bubble.left.and.bubble.right") }
        .tag(1)
      ScenesView()
        .tabItem { Label("Scenes", systemImage: "list.bullet") }
        .tag(2)
      LinesView()
        .tabItem { Label("Lines", systemImage: "book") }
        .tag(3)
    }
    .toolbarBackground(ElaColor.bg, for: .tabBar)
    .toolbarBackground(.visible, for: .tabBar)
    .toolbarColorScheme(.dark, for: .tabBar)
    .fullScreenCover(item: $router.session) { active in
      DrillView(spec: active.spec)
    }
  }
}
