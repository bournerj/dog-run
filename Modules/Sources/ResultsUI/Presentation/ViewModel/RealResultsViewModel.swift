import Observation
import ProgressComponent
import RunComponent

@Observable
final class RealResultsViewModel: ResultsViewModel {
    private(set) var state: ResultsState?

    @ObservationIgnored private let level: Level
    @ObservationIgnored private let time: Duration
    @ObservationIgnored private let getLevels: any GetLevels
    @ObservationIgnored private let getProgress: any GetProgress
    @ObservationIgnored private let recordRunResult: any RecordRunResult
    @ObservationIgnored private let onNext: (Level) -> Void
    @ObservationIgnored private let onRetry: () -> Void
    @ObservationIgnored private let onCourses: () -> Void

    init(
        level: Level,
        time: Duration,
        getLevels: any GetLevels,
        getProgress: any GetProgress,
        recordRunResult: any RecordRunResult,
        onNext: @escaping (Level) -> Void,
        onRetry: @escaping () -> Void,
        onCourses: @escaping () -> Void
    ) {
        self.level = level
        self.time = time
        self.getLevels = getLevels
        self.getProgress = getProgress
        self.recordRunResult = recordRunResult
        self.onNext = onNext
        self.onRetry = onRetry
        self.onCourses = onCourses
    }

    func load() {
        guard state == nil else { return }
        let earned = level.stars(for: time)
        let record = recordRunResult(course: level.number, time: time, stars: earned)
        let totalStars = getProgress().totalStars
        let next = getLevels().first { $0.number == level.number + 1 && $0.isUnlocked(totalStars: totalStars) }

        let badge: ResultsState.Badge? =
            if record.previousBest == nil { .firstFinish }
            else if record.isNewBest, let improvement = record.improvement { .newBest(improvement: improvement) }
            else { nil }
        let detail: ResultsState.Detail = switch earned {
        case 3: .gold
        case 2: .twoStars(toBeat: level.goldTime)
        default: .oneStar(toBeat: level.parTime)
        }
        state = ResultsState(time: time, stars: earned, badge: badge, detail: detail, next: next)
    }

    func next() {
        if let next = state?.next { onNext(next) }
    }

    func retry() { onRetry() }
    func courses() { onCourses() }
}
