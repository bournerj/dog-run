import CacheTest
import ProgressComponent
import RunComponent
import Synchronization
import Testing
@testable import RunUI

@Suite struct RealRunViewModelTests {
    private let components = RunComponentAssembler()
    private let progress = ProgressComponentAssembler(cacheProvider: TestCacheProvider())

    private func makeSUT(
        assist: TimingAssist = .standard,
        closesTutorial: Bool = true,
        tapSpy: TapSpy = TapSpy(),
        onFinished: @escaping (RunState) -> Void = { _ in },
        onQuit: @escaping () -> Void = {}
    ) -> RealRunViewModel {
        let sut = RealRunViewModel(
            level: components.getLevels()[0],
            assist: assist,
            startRun: components.startRun,
            advanceRun: components.advanceRun,
            tapInRun: SpyTapInRun(wrapped: components.tapInRun, spy: tapSpy),
            duckInRun: components.duckInRun,
            showTipOnce: progress.showTipOnce,
            onFinished: onFinished,
            onQuit: onQuit
        )
        if closesTutorial { sut.dismissTutorial() }
        return sut
    }

    @Test func theHowToPlayCardComesUpOnTheFirstRunOnly() {
        let first = makeSUT(closesTutorial: false)
        #expect(first.state.showsTutorial)

        let second = makeSUT(closesTutorial: false)
        #expect(!second.state.showsTutorial)
    }

    @Test func theRunWaitsWhileTheHowToPlayCardIsUp() {
        let sut = makeSUT(closesTutorial: false)

        sut.advance(by: 0.05)
        sut.tap()
        #expect(sut.state.run.countdownNumber == 3)
        #expect(sut.state.run.clock == -3)

        sut.dismissTutorial()
        sut.advance(by: 0.05)
        #expect(sut.state.run.clock > -3)
    }

    @Test func startsCountingDown() {
        let sut = makeSUT()

        #expect(sut.state.run.countdownNumber == 3)
        #expect(!sut.state.isPaused)
    }

    @Test func advancingMovesTheRunOn() {
        let sut = makeSUT()

        sut.advance(by: 0.05)
        sut.advance(by: 0.05)

        #expect(sut.state.run.clock > -3)
    }

    @Test func aLongGapDoesNotJumpTheRun() {
        let sut = makeSUT()

        sut.advance(by: 30)

        #expect(sut.state.run.clock <= -2.89)
    }

    @Test func tapGoesToTheRun() {
        let spy = TapSpy()
        let sut = makeSUT(tapSpy: spy)

        sut.tap()

        #expect(spy.count == 1)
    }

    @Test func pausingStopsTheClockAndIgnoresTaps() {
        let spy = TapSpy()
        let sut = makeSUT(tapSpy: spy)
        sut.advance(by: 0.1)
        let before = sut.state.run.clock

        sut.pause()
        sut.advance(by: 0.1)
        sut.tap()

        #expect(sut.state.isPaused)
        #expect(sut.state.run.clock == before)
        #expect(spy.count == 0)
    }

    @Test func resumingCarriesOn() {
        let sut = makeSUT()
        sut.pause()
        sut.resume()
        sut.advance(by: 0.1)

        #expect(!sut.state.isPaused)
        #expect(sut.state.run.clock > -3)
    }

    @Test func restartingStartsTheCountdownAgain() {
        let sut = makeSUT()
        for _ in 0..<60 { sut.advance(by: 0.1) }
        sut.pause()

        sut.restart()

        #expect(sut.state.run.countdownNumber == 3)
        #expect(!sut.state.isPaused)
        #expect(sut.state.run.distance == 0)
    }

    @Test func quittingTellsTheCaller() {
        let quits = Counter()
        let sut = makeSUT(onQuit: { quits.increment() })

        sut.quit()

        #expect(quits.value == 1)
    }

    @Test func finishingReportsOnceAfterAShortPause() {
        let finished = Counter()
        let sut = makeSUT(onFinished: { _ in finished.increment() })

        // Nobody taps; the dog still gets to the line.
        for _ in 0..<2_000 { sut.advance(by: 0.1) }

        #expect(sut.state.run.phase == .finished)
        #expect(finished.value == 1)
    }

    @Test func aTapMakesTheDogJump() {
        let sut = makeSUT()
        for _ in 0..<40 { sut.advance(by: 0.1) }

        sut.touchDown()
        sut.touchUp()
        sut.advance(by: 0.1)
        sut.advance(by: 0.1)

        #expect(sut.state.scene.height > 0.3)
    }

    @Test func aQuickTouchJumpsOnRelease() {
        let spy = TapSpy()
        let sut = makeSUT(tapSpy: spy)
        for _ in 0..<31 { sut.advance(by: 0.1) }

        sut.touchDown()
        sut.advance(by: 0.05)
        #expect(spy.count == 0)
        sut.touchUp()

        #expect(spy.count == 1)
    }

    @Test func holdingTheScreenDucksUntilRelease() {
        let spy = TapSpy()
        let sut = makeSUT(tapSpy: spy)
        for _ in 0..<31 { sut.advance(by: 0.1) }

        sut.touchDown()
        sut.advance(by: 0.1)
        sut.advance(by: 0.1)
        #expect(sut.state.scene.isDucking)

        sut.touchUp()
        sut.advance(by: 0.02)

        #expect(!sut.state.scene.isDucking)
        #expect(spy.count == 0)
    }

    @Test func aTouchBeforeGoCountsAtOnce() {
        let spy = TapSpy()
        let sut = makeSUT(tapSpy: spy)

        sut.touchDown()

        #expect(spy.count == 1)
        sut.touchUp()
        #expect(spy.count == 1)
    }

    /// Every hint that came up while a run played itself out, in order, without repeats of the same frame.
    private func hintsShown(_ sut: RealRunViewModel, seconds: Int = 200) -> [RunScreenState.Prompt] {
        var seen: [RunScreenState.Prompt] = []
        for _ in 0..<(seconds * 10) {
            sut.advance(by: 0.1)
            if let prompt = sut.state.prompt, prompt != seen.last { seen.append(prompt) }
        }
        return seen
    }

    @Test func eachKindOfThingGetsAHintOnlyOnce() {
        let hints = hintsShown(makeSUT())
        let kinds = hints.compactMap { prompt -> String? in
            if case .ahead(let kind, let elevated) = prompt { return kind.rawValue + (elevated ? "_air" : "") }
            return nil
        }

        #expect(kinds.contains("snail"))
        #expect(kinds.contains("turtle"))
        #expect(Set(kinds).count == kinds.count)
    }

    @Test func hintsAreNotShownAgainOnTheNextRun() {
        _ = hintsShown(makeSUT())

        let second = hintsShown(makeSUT())
        let ahead = second.filter { if case .ahead = $0 { true } else { false } }

        #expect(ahead.isEmpty)
    }

    @Test func theScenePlacesEveryEncounterOfTheCourse() {
        let sut = makeSUT()

        #expect(sut.state.scene.obstacles.count == components.getLevels()[0].encounters.count)
        #expect(sut.state.scene.finishPosition == components.getLevels()[0].length)
    }

    @Test func waitForMeShowsATapPromptAtTheObstacle() {
        let sut = makeSUT(assist: .waitForMe)

        for _ in 0..<600 { sut.advance(by: 0.1) }

        #expect(sut.state.run.isWaitingForTap)
        #expect(sut.state.prompt == .waiting(.jump))
    }

    @Test func aResultShowsForAMoment() {
        let sut = makeSUT(assist: .waitForMe)
        for _ in 0..<600 { sut.advance(by: 0.1) }

        sut.tap()
        for _ in 0..<8 { sut.advance(by: 0.1) }

        #expect(sut.state.outcome?.result == .dodged)
        for _ in 0..<12 { sut.advance(by: 0.1) }
        #expect(sut.state.outcome == nil)
    }
}

private nonisolated final class Counter: Sendable {
    private let count = Mutex(0)
    var value: Int { count.withLock { $0 } }
    func increment() { count.withLock { $0 += 1 } }
}

private nonisolated final class TapSpy: Sendable {
    private let taps = Mutex(0)
    var count: Int { taps.withLock { $0 } }
    func record() { taps.withLock { $0 += 1 } }
}

/// Passes taps to the real rules and counts them.
private nonisolated struct SpyTapInRun: TapInRun {
    let wrapped: any TapInRun
    let spy: TapSpy

    func callAsFunction(_ state: RunState) -> RunState {
        spy.record()
        return wrapped(state)
    }
}
