import Observation
import ProgressComponent
import RunComponent

@Observable
final class RealCoursesViewModel: CoursesViewModel {
    private(set) var state = CoursesState()

    @ObservationIgnored private let getLevels: any GetLevels
    @ObservationIgnored private let getProgress: any GetProgress
    @ObservationIgnored private let onStart: (Level) -> Void
    /// A course the screen was asked to show chosen, such as after Retry.
    @ObservationIgnored private let preselected: Int?

    init(
        getLevels: any GetLevels,
        getProgress: any GetProgress,
        preselected: Int? = nil,
        onStart: @escaping (Level) -> Void
    ) {
        self.getLevels = getLevels
        self.getProgress = getProgress
        self.preselected = preselected
        self.onStart = onStart
    }

    func load() {
        let progress = getProgress()
        let rows = getLevels().map { level in
            CoursesState.Row(
                level: level,
                progress: progress.courses[level.number],
                isLocked: !level.isUnlocked(totalStars: progress.totalStars)
            )
        }
        state.rows = rows
        state.totalStars = progress.totalStars
        // Keep the player's choice; otherwise offer the next course to beat.
        if state.selected == nil || rows.first(where: { $0.level.number == state.selected })?.isLocked == true {
            state.selected = preselected ?? defaultSelection(rows)
        }
    }

    func select(_ number: Int) {
        guard let row = state.rows.first(where: { $0.level.number == number }), !row.isLocked else { return }
        state.selected = number
    }

    func start() {
        guard let level = state.selectedLevel else { return }
        onStart(level)
    }

    /// The first open course that has not been finished, or else the last open one.
    private func defaultSelection(_ rows: [CoursesState.Row]) -> Int? {
        let open = rows.filter { !$0.isLocked }
        return (open.first { $0.progress == nil } ?? open.last)?.level.number
    }
}
