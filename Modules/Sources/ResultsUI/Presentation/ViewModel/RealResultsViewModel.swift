import Observation
import ProgressComponent
import RewardsComponent
import RunComponent

@Observable
final class RealResultsViewModel: ResultsViewModel {
    private(set) var state: ResultsState?

    @ObservationIgnored private let level: Level
    @ObservationIgnored private let time: Duration
    @ObservationIgnored private let highlights: RunHighlights
    @ObservationIgnored private let recordRunRewards: any RecordRunRewards
    @ObservationIgnored private let getLevels: any GetLevels
    @ObservationIgnored private let getProgress: any GetProgress
    @ObservationIgnored private let recordRunResult: any RecordRunResult
    @ObservationIgnored private let onNext: (Level) -> Void
    @ObservationIgnored private let onRetry: () -> Void
    @ObservationIgnored private let onCourses: () -> Void

    init(
        level: Level,
        time: Duration,
        highlights: RunHighlights = RunHighlights(),
        getLevels: any GetLevels,
        getProgress: any GetProgress,
        recordRunResult: any RecordRunResult,
        recordRunRewards: any RecordRunRewards,
        onNext: @escaping (Level) -> Void,
        onRetry: @escaping () -> Void,
        onCourses: @escaping () -> Void
    ) {
        self.level = level
        self.time = time
        self.highlights = highlights
        self.recordRunRewards = recordRunRewards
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
        let reward = recordRunRewards(RunSummary(
            stars: earned,
            hitGoExactly: highlights.hitGoExactly,
            cheetahRides: highlights.cheetahRides,
            hops: highlights.hops
        ))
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
        state = ResultsState(time: time, stars: earned, badge: badge, detail: detail, next: next, reward: reward)
    }

    func next() {
        if let next = state?.next { onNext(next) }
    }

    func retry() { onRetry() }
    func courses() { onCourses() }
}
