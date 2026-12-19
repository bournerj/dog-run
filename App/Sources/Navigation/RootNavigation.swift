import DesignSystem
import RunComponent
import SwiftUI

/// Home → Courses → Run → Results. Where each button leads is decided here, so
/// the screens know nothing about each other.
struct RootNavigation: View {
    let compositionRoot: CompositionRoot

    /// One time through a course, from the countdown to its results.
    private struct Session: Identifiable {
        enum Stage {
            case running
            case results(time: Duration)
        }

        let id = UUID()
        let level: Level
        var stage: Stage = .running
    }

    private enum Destination: Hashable {
        case courses
    }

    @State private var path: [Destination] = []
    @State private var session: Session?
    /// Changes when the course list must be read again after a run.
    @State private var coursesVersion = 0
    @State private var lastLevel: Int?

    var body: some View {
        Group {
            // Only one 3D scene may be alive at a time: with two, the second
            // draws nothing. So Home goes away while a run is on screen.
            if let session {
                sessionScreen(session)
            } else {
                NavigationStack(path: $path) {
                    compositionRoot.homeUIAssembler.makeHomeScreen { path.append(.courses) }
                        .navigationDestination(for: Destination.self) { _ in
                            compositionRoot.homeUIAssembler
                                .makeCoursesScreen(preselected: lastLevel, onStart: begin)
                                .id(coursesVersion)
                        }
                }
            }
        }
    }

    @ViewBuilder
    private func sessionScreen(_ session: Session) -> some View {
        switch session.stage {
        case .running:
            compositionRoot.runUIAssembler.makeRunScreen(
                level: session.level,
                assist: compositionRoot.timingAssist,
                onFinished: { run in
                    guard let time = run.finishTime else { return }
                    self.session?.stage = .results(time: time)
                },
                onQuit: { leave(toHome: true) }
            )
            .id(session.id)
        case .results(let time):
            compositionRoot.resultsUIAssembler.makeResultsScreen(
                level: session.level,
                time: time,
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
