import CacheTest
import ProgressComponent
import RunComponent
import Synchronization
import Testing
@testable import HomeUI

@Suite struct RealCoursesViewModelTests {
    private let run = RunComponentAssembler()
    private let progress = ProgressComponentAssembler(cacheProvider: TestCacheProvider())

    private func makeSUT(preselected: Int? = nil, onStart: @escaping (Level) -> Void = { _ in }) -> RealCoursesViewModel {
        RealCoursesViewModel(
            getLevels: run.getLevels,
            getProgress: progress.getProgress,
            preselected: preselected,
            onStart: onStart
        )
    }

    @Test func listsEveryCourseAndLocksTheLaterOnes() {
        let sut = makeSUT()
        sut.load()

        #expect(sut.state.rows.map(\.level.number) == [1, 2, 3, 4, 5])
        #expect(sut.state.rows.map(\.isLocked) == [false, false, false, true, true])
    }

    @Test func choosesTheFirstUnfinishedCourse() {
        _ = progress.recordRunResult(course: 1, time: .seconds(45), stars: 2)
        let sut = makeSUT()
        sut.load()

        #expect(sut.state.selected == 2)
    }

    @Test func choosesTheLastOpenCourseWhenAllAreFinished() {
        for course in 1...3 { _ = progress.recordRunResult(course: course, time: .seconds(50), stars: 1) }
        let sut = makeSUT()
        sut.load()

        #expect(sut.state.selected == 3)
    }

    @Test func aLockedCourseCannotBeChosen() {
        let sut = makeSUT()
        sut.load()

        sut.select(4)

        #expect(sut.state.selected == 1)
    }

    @Test func earningStarsOpensTheNextCourse() {
        for course in 1...2 { _ = progress.recordRunResult(course: course, time: .seconds(40), stars: 3) }
        let sut = makeSUT()
        sut.load()

        #expect(sut.state.totalStars == 6)
        #expect(sut.state.rows[3].isLocked == false)
        #expect(sut.state.rows[4].isLocked == true)
    }

    @Test func showsBestTimeAndStars() {
        _ = progress.recordRunResult(course: 1, time: .milliseconds(42_100), stars: 3)
        let sut = makeSUT()
        sut.load()

        #expect(sut.state.rows[0].progress == CourseProgress(bestTime: .milliseconds(42_100), stars: 3))
        #expect(sut.state.rows[1].progress == nil)
    }

    @Test func startingPassesTheChosenCourse() {
        let started = Mutex<Int?>(nil)
        let sut = makeSUT(onStart: { level in started.withLock { $0 = level.number } })
        sut.load()
        sut.select(3)

        sut.start()

        #expect(started.withLock { $0 } == 3)
    }

    @Test func keepsThePlayersChoiceWhenReloaded() {
        let sut = makeSUT()
        sut.load()
        sut.select(3)

        sut.load()

        #expect(sut.state.selected == 3)
    }

    @Test func anAskedForCourseStartsChosen() {
        let sut = makeSUT(preselected: 3)
        sut.load()

        #expect(sut.state.selected == 3)
    }
}
