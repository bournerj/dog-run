import DesignSystem
import RewardsComponent
import RunComponent
import ShopUI
import SettingsComponent
import SwiftUI

/// Home → Courses → Run → Results. Where each button leads is decided here, so
/// the screens know nothing about each other.
struct RootNavigation: View {
    let compositionRoot: CompositionRoot

    /// One time through a course, from the countdown to its results.
    private struct Session: Identifiable {
        enum Stage {
            case running
            case results(time: Duration, highlights: RunHighlights)
        }

        let id = UUID()
        let level: Level
        var stage: Stage = .running
    }

    private enum Destination: Hashable {
        case courses
        case settings
        case achievements
    }

    @State private var path: [Destination] = []
    @State private var session: Session?
    /// Changes when the course list must be read again after a run.
    @State private var coursesVersion = 0
    @State private var lastLevel: Int?
    /// What the player chose in Settings, applied as soon as it changes.
    @State private var settings: Settings
    /// What Biscuit wears, shown in every 3D scene.
    @State private var outfit: Outfit
    /// The Shop replaces Home while it is open: two 3D scenes cannot be alive at once.
    @State private var showsShop = false

    init(compositionRoot: CompositionRoot) {
        self.compositionRoot = compositionRoot
        _settings = State(initialValue: compositionRoot.settings())
        _outfit = State(initialValue: compositionRoot.outfit())
    }

    var body: some View {
        Group {
            // Only one 3D scene may be alive at a time: with two, the second
            // draws nothing. So Home goes away while a run is on screen.
            if let session {
                sessionScreen(session)
            } else if showsShop {
                compositionRoot.shopUIAssembler.makeShopScreen(
                    onOutfitChanged: { outfit = $0 },
                    onClose: { showsShop = false }
                )
            } else {
                NavigationStack(path: $path) {
                    compositionRoot.homeUIAssembler.makeHomeScreen(
                        onPlay: { path.append(.courses) },
                        onShop: { showsShop = true },
                        onSettings: { path.append(.settings) },
                        onAchievements: { path.append(.achievements) }
                    )
                    .navigationDestination(for: Destination.self) { destination in
                        switch destination {
                        case .courses:
                            compositionRoot.homeUIAssembler
                                .makeCoursesScreen(preselected: lastLevel, onStart: begin)
                                .id(coursesVersion)
                        case .settings:
                            compositionRoot.settingsUIAssembler.makeSettingsScreen { settings = $0 }
                        case .achievements:
                            compositionRoot.achievementsUIAssembler.makeAchievementsScreen()
                        }
                    }
                }
            }
        }
        .preferredColorScheme(colorScheme)
        .environment(\.dsDogOutfit, outfit.designSystem)
    }

    private var colorScheme: ColorScheme? {
        switch settings.theme {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    @ViewBuilder
    private func sessionScreen(_ session: Session) -> some View {
        switch session.stage {
        case .running:
            compositionRoot.runUIAssembler.makeRunScreen(
                level: session.level,
                assist: compositionRoot.timingAssist(for: settings),
                autoHop: settings.autoHop,
                hapticsEnabled: settings.haptics,
                onFinished: { run in
                    guard let time = run.finishTime else { return }
                    self.session?.stage = .results(time: time, highlights: run.highlights)
                },
                onQuit: { leave(toHome: true) }
            )
            .id(session.id)
        case .results(let time, let highlights):
            compositionRoot.resultsUIAssembler.makeResultsScreen(
                level: session.level,
                time: time,
                highlights: highlights,
                onNext: begin,
                onRetry: { begin(session.level) },
                onCourses: { leave(toHome: false) }
            )
            .id(session.id)
        }
    }

    private func begin(_ level: Level) {
        lastLevel = level.number
        session = Session(level: level)
    }

    private func leave(toHome: Bool) {
        coursesVersion += 1
        if toHome { path = [] }
        session = nil
    }
}
