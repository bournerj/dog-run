import Testing
@testable import RunComponent

@Suite struct RunTests {
    private let assembler = RunComponentAssembler()

    /// A short flat course with one encounter 80 m in.
    private func level(_ kind: EncounterKind = .turtle, at position: Double = 80, length: Double = 200) -> Level {
        Level(
            number: 1,
            length: length,
            parTime: .seconds(30),
            goldTime: .seconds(20),
            starsToUnlock: 0,
            encounters: [Encounter(kind: kind, position: position)]
        )
    }

    private func run(_ state: RunState, seconds: Double) -> RunState {
        assembler.advanceRun(state, by: seconds)
    }

    /// Advances until the next encounter's arrival is `arrival` seconds away.
    private func advance(_ state: RunState, untilArrival arrival: Double) -> RunState {
        var state = state
        while state.phase != .finished,
              state.nextEncounter < state.level.encounters.count,
              state.timeToArrival(of: state.level.encounters[state.nextEncounter]) > arrival {
            state = run(state, seconds: 1.0 / 60)
        }
        return state
    }

    // MARK: Countdown and launch

    @Test func countsDownFromThree() {
        let state = assembler.startRun(level: level(), assist: .standard)

        #expect(state.countdownNumber == 3)
        #expect(state.phase == .countdown)
        #expect(run(state, seconds: 2.1).countdownNumber == 1)
        #expect(run(state, seconds: 2.1).distance == 0)
    }

    @Test func runStartsAtGo() {
        let state = run(assembler.startRun(level: level(), assist: .standard), seconds: 3.5)

        #expect(state.phase == .running)
        #expect(state.distance > 0)
    }

    @Test func tapOnGoIsAPerfectLaunch() {
        var state = run(assembler.startRun(level: level(), assist: .standard), seconds: 3.0)
        state = assembler.tapInRun(state)

        #expect(state.launch == .perfect)
        #expect(state.effects.first?.delta == 0.5)
    }

    @Test func earlyTapGivesTenPercent() {
        var state = run(assembler.startRun(level: level(), assist: .standard), seconds: 2.5)
        state = assembler.tapInRun(state)

        #expect(state.launch == .good)
        #expect(state.effects.first?.delta == 0.1)
    }

    @Test func noTapGivesTwentyFivePercent() {
        let state = run(assembler.startRun(level: level(), assist: .standard), seconds: 3.5)

        #expect(state.launch == .miss)
        #expect(state.effects.first?.delta == 0.25)
    }

    @Test func aTapMuchTooEarlyIsIgnored() {
        var state = run(assembler.startRun(level: level(), assist: .standard), seconds: 0.5)
        state = assembler.tapInRun(state)

        #expect(state.launch == nil)
    }

    @Test func launchBoostSpeedsUpTheDog() {
        var boosted = run(assembler.startRun(level: level(), assist: .standard), seconds: 3.0)
        boosted = run(assembler.tapInRun(boosted), seconds: 1)
        let plain = run(run(assembler.startRun(level: level(), assist: .standard), seconds: 3.5), seconds: 3.5)

        #expect(boosted.speed > 1.3)
        #expect(plain.speed < boosted.speed || plain.effects.isEmpty)
    }

    // MARK: Encounters

    @Test func perfectTapOverATurtleCostsNothing() {
        var state = run(assembler.startRun(level: level(.turtle), assist: .standard), seconds: 3.5)
        state = advance(state, untilArrival: 0.05)
        state = assembler.tapInRun(state)

        #expect(state.lastOutcome?.grade == .perfect)
        #expect(state.effects.allSatisfy { $0.delta > 0 })
    }

    @Test func missingATurtleSlowsTheDog() {
        var state = run(assembler.startRun(level: level(.turtle), assist: .standard), seconds: 3.5)
        state = advance(state, untilArrival: -0.5)
        state = run(state, seconds: 0.1)

        #expect(state.lastOutcome?.grade == .miss)
        #expect(state.effects.contains { $0.delta == -0.30 })
    }

    @Test func tapTooEarlyIsAMiss() {
        var state = run(assembler.startRun(level: level(.snail), assist: .standard), seconds: 3.5)
        state = advance(state, untilArrival: 1.1)
        state = assembler.tapInRun(state)

        #expect(state.lastOutcome?.grade == .miss)
    }

    @Test func tapWithNoRingYetDoesNothing() {
        var state = run(assembler.startRun(level: level(.snail, at: 150), assist: .standard), seconds: 4)
        state = assembler.tapInRun(state)

        #expect(state.lastOutcome == nil)
    }

    @Test func foodGivesABoostEvenWhenMissed() {
        var state = run(assembler.startRun(level: level(.food), assist: .standard), seconds: 3.5)
        state = advance(state, untilArrival: -0.6)
        state = run(state, seconds: 0.1)

        #expect(state.lastOutcome?.grade == .miss)
        #expect(state.effects.contains { $0.delta == 0.10 })
    }

    @Test func cheetahRideGivesDoubleSpeedForFiveSeconds() {
        var state = run(assembler.startRun(level: level(.cheetah, length: 600), assist: .standard), seconds: 3.5)
        state = advance(state, untilArrival: 0.05)
        state = assembler.tapInRun(state)

        #expect(state.isRidingCheetah)
        #expect(state.rideRemaining == 5)
        state = run(state, seconds: 5.5)
        #expect(!state.isRidingCheetah)
    }

    @Test func aMissedCheetahRunsPast() {
        var state = run(assembler.startRun(level: level(.cheetah), assist: .standard), seconds: 3.5)
        state = advance(state, untilArrival: -0.6)
        state = run(state, seconds: 0.1)

        #expect(state.lastOutcome?.grade == .miss)
        #expect(!state.isRidingCheetah)
    }

    @Test func speedStaysBetweenFloorAndCeiling() {
        let course = Level(
            number: 1,
            length: 2000,
            parTime: .seconds(300),
            goldTime: .seconds(200),
            starsToUnlock: 0,
            encounters: [Encounter(kind: .sloth, position: 70), Encounter(kind: .sloth, position: 75), Encounter(kind: .sloth, position: 80)]
        )
        var state = run(assembler.startRun(level: course, assist: .standard), seconds: 3.5)
        var slowest = 1.0
        for _ in 0..<600 {
            state = run(state, seconds: 0.05)
            slowest = min(slowest, state.speed)
        }

        #expect(slowest >= 0.4)
        #expect(state.speed <= 2.0)
    }

    // MARK: Timing assist

    @Test func wideWindowForgivesANearMiss() {
        var state = run(assembler.startRun(level: level(.turtle), assist: .wide), seconds: 3.5)
        state = advance(state, untilArrival: 0.20)
        state = assembler.tapInRun(state)

        #expect(state.lastOutcome?.grade == .perfect)
    }

    @Test func standardWindowDoesNotForgiveThatTap() {
        var state = run(assembler.startRun(level: level(.turtle), assist: .standard), seconds: 3.5)
        state = advance(state, untilArrival: 0.20)
        state = assembler.tapInRun(state)

        #expect(state.lastOutcome?.grade == .good)
    }

    @Test func waitForMePausesUntilTheTap() {
        var state = run(assembler.startRun(level: level(.turtle), assist: .waitForMe), seconds: 3.5)
        state = run(state, seconds: 20)
        let paused = state

        #expect(state.isWaitingForTap)
        #expect(run(state, seconds: 5) == paused)

        state = assembler.tapInRun(state)
        #expect(state.lastOutcome?.grade == .perfect)
        #expect(!state.isWaitingForTap)
    }

    // MARK: Finish

    @Test func runFinishesAtTheEndOfTheCourse() {
        var state = run(assembler.startRun(level: level(.food, at: 40, length: 100), assist: .standard), seconds: 3)
        state = assembler.tapInRun(state)
        state = run(state, seconds: 60)

        #expect(state.phase == .finished)
        #expect(state.distance == 100)
        #expect((state.finishTime ?? .zero) > .seconds(5))
        #expect((state.finishTime ?? .zero) < .seconds(15))
    }

    @Test func aFinishedRunStaysFinished() {
        var state = run(assembler.startRun(level: level(.food, at: 40, length: 100), assist: .standard), seconds: 60)
        let finished = state
        state = run(assembler.tapInRun(state), seconds: 5)

        #expect(state == finished)
    }

    // MARK: Courses and stars

    @Test func starsFollowParAndGold() {
        let course = level()

        #expect(course.stars(for: .seconds(35)) == 1)
        #expect(course.stars(for: .seconds(30)) == 2)
        #expect(course.stars(for: .seconds(20)) == 3)
    }

    @Test func laterCoursesNeedStars() {
        let levels = assembler.getLevels()

        #expect(levels.count == 5)
        #expect(levels[0].isUnlocked(totalStars: 0))
        #expect(!levels[3].isUnlocked(totalStars: 5))
        #expect(levels[3].isUnlocked(totalStars: 6))
        #expect(levels[4].starsToUnlock == 9)
    }

    @Test func everyCourseIsWinnableInItsGoldTime() {
        // Full speed with no boosts must still get gold within reach: the
        // course is not longer than gold time at 1.4x speed.
        for level in assembler.getLevels() {
            #expect(level.length / (8.0 * 1.4) <= level.goldTime / .seconds(1))
        }
    }

    @Test func encountersAreInOrderAndInsideTheCourse() {
        for level in assembler.getLevels() {
            let positions = level.encounters.map(\.position)
            #expect(positions == positions.sorted())
            #expect(positions.allSatisfy { $0 > 0 && $0 < level.length })
        }
    }
}
