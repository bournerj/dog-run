import CacheTest
import ProgressComponent
import RewardsComponent
import RunComponent
import Synchronization
import Testing
@testable import ResultsUI

@Suite struct RealResultsViewModelTests {
    private let run = RunComponentAssembler()
    private let rewards = RewardsComponentAssembler(cacheProvider: TestCacheProvider())
    private let progress = ProgressComponentAssembler(cacheProvider: TestCacheProvider())

    private var level: Level { run.getLevels()[0] }  // par 46 s, gold 40 s

    private func makeSUT(
        time: Duration,
        onNext: @escaping (Level) -> Void = { _ in },
        onRetry: @escaping () -> Void = {},
        onCourses: @escaping () -> Void = {}
    ) -> RealResultsViewModel {
        RealResultsViewModel(
            level: level,
            time: time,
            getLevels: run.getLevels,
            getProgress: progress.getProgress,
            recordRunResult: progress.recordRunResult,
            recordRunRewards: rewards.recordRunRewards,
            onNext: onNext,
            onRetry: onRetry,
            onCourses: onCourses
        )
    }

    @Test func theRunPaysBonesAndCountsTowardsAchievements() {
        let sut = makeSUT(time: .seconds(44))

        sut.load()

        #expect(sut.state?.reward.runBones == 20)
        #expect(sut.state?.reward.completed == [.firstFinish])
        #expect(rewards.getShop().bones == 40)
    }

    @Test func nothingToShowUntilLoaded() {
        #expect(makeSUT(time: .seconds(44)).state == nil)
    }

    @Test func slowFinishEarnsOneStarAndSaysWhatBeatsPar() {
        let sut = makeSUT(time: .seconds(55))
        sut.load()

        #expect(sut.state?.stars == 1)
        #expect(sut.state?.detail == .oneStar(toBeat: .seconds(46)))
    }

    @Test func parFinishEarnsTwoStars() {
        let sut = makeSUT(time: .seconds(44))
        sut.load()

        #expect(sut.state?.stars == 2)
        #expect(sut.state?.detail == .twoStars(toBeat: .seconds(40)))
    }

    @Test func goldFinishEarnsThree() {
        let sut = makeSUT(time: .seconds(39))
        sut.load()

        #expect(sut.state?.stars == 3)
        #expect(sut.state?.detail == .gold)
    }

    @Test func firstFinishIsMarkedAsSuch() {
        let sut = makeSUT(time: .seconds(44))
        sut.load()

        #expect(sut.state?.badge == .firstFinish)
    }

    @Test func fasterSecondFinishSaysByHowMuch() {
        _ = progress.recordRunResult(course: 1, time: .milliseconds(46_000), stars: 2)
        let sut = makeSUT(time: .milliseconds(44_400))
        sut.load()

        #expect(sut.state?.badge == .newBest(improvement: .milliseconds(1_600)))
    }

    @Test func slowerSecondFinishHasNoBadge() {
        _ = progress.recordRunResult(course: 1, time: .seconds(40), stars: 3)
        let sut = makeSUT(time: .seconds(44))
        sut.load()

        #expect(sut.state?.badge == nil)
    }

    @Test func loadingTwiceSavesTheRunOnce() {
        let sut = makeSUT(time: .seconds(44))
        sut.load()
        sut.load()

        #expect(sut.state?.badge == .firstFinish)
        #expect(progress.getProgress().courses[1]?.bestTime == .seconds(44))
    }

    @Test func theNextCourseIsOfferedWhenOpen() {
        let sut = makeSUT(time: .seconds(44))
        sut.load()

        #expect(sut.state?.next?.number == 2)
    }

    @Test func noNextCourseWhenItIsStillLocked() {
        _ = progress.recordRunResult(course: 1, time: .seconds(40), stars: 3)
        _ = progress.recordRunResult(course: 2, time: .seconds(60), stars: 1)
        let sut = RealResultsViewModel(
            level: run.getLevels()[2],
            time: .seconds(90),
            getLevels: run.getLevels,
            getProgress: progress.getProgress,
            recordRunResult: progress.recordRunResult,
            recordRunRewards: rewards.recordRunRewards,
            onNext: { _ in }, onRetry: {}, onCourses: {}
        )
        sut.load()

        // 3 + 1 + 1 = 5 stars; the fourth course needs 6.
        #expect(sut.state?.next == nil)
    }

    @Test func buttonsTellTheCaller() {
        let calls = Mutex<[String]>([])
        let sut = makeSUT(
            time: .seconds(45),
            onNext: { level in calls.withLock { $0.append("next \(level.number)") } },
            onRetry: { calls.withLock { $0.append("retry") } },
            onCourses: { calls.withLock { $0.append("courses") } }
        )
        sut.load()

        sut.next()
        sut.retry()
        sut.courses()

        #expect(calls.withLock { $0 } == ["next 2", "retry", "courses"])
    }
}
