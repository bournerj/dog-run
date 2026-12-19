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

    // MARK: Jumping and ducking

    /// A run that has just started at GO, with one encounter.
    private func running(_ kind: EncounterKind, elevated: Bool = false, at position: Double = 120, length: Double = 400, assist: TimingAssist = .standard) -> RunState {
        let course = Level(
            number: 1,
            length: length,
            parTime: .seconds(30),
            goldTime: .seconds(20),
            starsToUnlock: 0,
            encounters: [Encounter(kind: kind, position: position, isElevated: elevated)]
        )
        return run(assembler.startRun(level: course, assist: assist), seconds: 3.5)
    }

    /// Taps so the top of the jump is over the encounter.
    private func jumpOver(_ state: RunState) -> RunState {
        assembler.tapInRun(advance(state, untilArrival: 0.31))
    }

    @Test func aTapMakesTheDogJump() {
        var state = running(.turtle)
        state = assembler.tapInRun(state)
        state = run(state, seconds: 0.3)

        #expect(state.isAirborne)
        state = run(state, seconds: 0.5)
        #expect(state.jumpProgress == nil)
        #expect(state.height == 0)
    }

    @Test func jumpingOverATurtleCostsNothing() {
        var state = jumpOver(running(.turtle))
        state = run(state, seconds: 1)

        #expect(state.lastOutcome?.result == .dodged)
        #expect(state.effects.allSatisfy { $0.delta > 0 })
    }

    @Test func runningIntoATurtleSlowsTheDog() {
        var state = advance(running(.turtle), untilArrival: -0.3)
        state = run(state, seconds: 0.1)

        #expect(state.lastOutcome?.result == .hit)
        #expect(state.effects.contains { $0.delta == -0.30 })
    }

    @Test func aSnailSlowsTheDogByTwentyPercent() {
        var state = advance(running(.snail), untilArrival: -0.2)
        state = run(state, seconds: 0.1)

        #expect(state.effects.contains { $0.delta == -0.20 })
    }

    @Test func jumpingTooEarlyLandsOnTheTurtle() {
        var state = assembler.tapInRun(advance(running(.turtle), untilArrival: 0.9))
        state = run(state, seconds: 1.5)

        #expect(state.lastOutcome?.result == .hit)
    }

    @Test func jumpingTooLateRunsIntoTheTurtle() {
        var state = assembler.tapInRun(advance(running(.turtle), untilArrival: 0.02))
        state = run(state, seconds: 1.5)

        #expect(state.lastOutcome?.result == .hit)
    }

    @Test func standingUnderASlothIsAHit() {
        var state = advance(running(.sloth), untilArrival: -0.3)
        state = run(state, seconds: 0.1)

        #expect(state.lastOutcome?.result == .hit)
        #expect(state.effects.contains { $0.delta == -0.45 })
    }

    @Test func duckingUnderASlothClearsIt() {
        var state = assembler.duckInRun(advance(running(.sloth), untilArrival: 0.5), isDucking: true)
        #expect(state.isDucking)
        state = advance(state, untilArrival: -0.5)
        state = assembler.duckInRun(run(state, seconds: 0.3), isDucking: false)
        state = run(state, seconds: 0.5)

        #expect(state.lastOutcome?.result == .dodged)
        #expect(state.effects.allSatisfy { $0.delta > 0 })
    }

    @Test func jumpingIntoASlothIsAHit() {
        var state = jumpOver(running(.sloth))
        state = run(state, seconds: 1)

        #expect(state.lastOutcome?.result == .hit)
    }

    @Test func duckingDoesNotWorkInTheAir() {
        var state = assembler.tapInRun(running(.turtle))
        state = assembler.duckInRun(run(state, seconds: 0.1), isDucking: true)

        #expect(!state.isDucking)
        state = run(state, seconds: 1)
        #expect(state.isDucking)
    }

    @Test func aTapJustBeforeLandingJumpsAgain() {
        var state = assembler.tapInRun(running(.turtle, at: 300))
        state = run(state, seconds: 0.5)
        state = assembler.tapInRun(state)
        state = run(state, seconds: 0.2)

        #expect(state.jumpProgress != nil)
        #expect(state.jumpProgress! < 0.5)
    }

    // MARK: Pick-ups

    @Test func runningThroughFoodGivesABoost() {
        var state = advance(running(.food), untilArrival: -0.2)
        state = run(state, seconds: 0.1)

        #expect(state.lastOutcome?.result == .collected)
        #expect(state.effects.contains { $0.delta == 0.30 })
    }

    @Test func jumpingOverGroundFoodMissesIt() {
        var state = jumpOver(running(.food))
        state = run(state, seconds: 1)

        #expect(state.lastOutcome == nil)
        #expect(state.effects.allSatisfy { $0.remaining < 3 })
    }

    @Test func floatingFoodNeedsAJump() {
        var jumped = jumpOver(running(.food, elevated: true))
        jumped = run(jumped, seconds: 1)
        var ran = advance(running(.food, elevated: true), untilArrival: -1.5)
        ran = run(ran, seconds: 0.5)

        #expect(jumped.lastOutcome?.result == .collected)
        #expect(ran.lastOutcome == nil)
    }

    @Test func runningOverATreadmillBoostsForSixSeconds() {
        var state = advance(running(.treadmill), untilArrival: -0.2)
        state = run(state, seconds: 0.1)

        #expect(state.effects.contains { $0.delta == 0.40 && $0.remaining > 5.5 })
    }

    @Test func jumpingOverATreadmillMissesIt() {
        var state = jumpOver(running(.treadmill))
        state = run(state, seconds: 1.2)

        #expect(state.lastOutcome == nil)
    }

    @Test func cheetahRideGivesDoubleSpeedForFiveSeconds() {
        var state = advance(running(.cheetah, length: 600), untilArrival: -0.2)
        state = run(state, seconds: 0.1)

        #expect(state.isRidingCheetah)
        #expect(state.rideRemaining! > 4.5)
        state = run(state, seconds: 5.5)
        #expect(!state.isRidingCheetah)
    }

    @Test func aCheetahOnTheGroundIsMissedByJumping() {
        var state = jumpOver(running(.cheetah))
        state = run(state, seconds: 1.2)

        #expect(!state.isRidingCheetah)
    }

    @Test func obstaclesAreSkippedWhileRidingACheetah() {
        let course = Level(
            number: 1, length: 600, parTime: .seconds(30), goldTime: .seconds(20), starsToUnlock: 0,
            encounters: [Encounter(kind: .cheetah, position: 80), Encounter(kind: .turtle, position: 130)]
        )
        var state = run(assembler.startRun(level: course, assist: .standard), seconds: 3.5)
        state = run(state, seconds: 9)

        #expect(state.settledEncounters == 2)
        #expect(state.lastOutcome?.kind == .cheetah)
    }

    @Test func speedStaysBetweenFloorAndCeiling() {
        let course = Level(
            number: 1,
            length: 4000,
            parTime: .seconds(300),
            goldTime: .seconds(200),
            starsToUnlock: 0,
            encounters: [Encounter(kind: .sloth, position: 100), Encounter(kind: .sloth, position: 106), Encounter(kind: .sloth, position: 112)]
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

    @Test func theDogRunsAtTwentyFourMetresASecond() {
        let course = level(.food, at: 150, length: 400)
        var state = run(assembler.startRun(level: course, assist: .standard), seconds: 3.0)
        state = run(state, seconds: 4)
        // 100% speed plus the +25% for no launch tap, easing in.
        #expect(state.distance > 24 * 4 * 1.0)
        #expect(state.distance < 24 * 4 * 1.3)
    }

    // MARK: Timing assist

    @Test func wideClearancesForgiveMoreNearMisses() {
        // Jumps a touch late, across a range of timings.
        func dodges(_ assist: TimingAssist) -> [Bool] {
            stride(from: 0.06, through: 0.2, by: 0.01).map { arrival in
                var state = assembler.tapInRun(advance(running(.turtle, assist: assist), untilArrival: arrival))
                state = run(state, seconds: 1.5)
                return state.lastOutcome?.result == .dodged
            }
        }
        let standard = dodges(.standard)
        let wide = dodges(.wide)

        #expect(wide.filter { $0 }.count > standard.filter { $0 }.count)
        #expect(zip(standard, wide).allSatisfy { !$0 || $1 })
    }

    @Test func waitForMeStopsAtAnObstacleUntilTheTap() {
        var state = running(.turtle, assist: .waitForMe)
        state = run(state, seconds: 20)
        let paused = state

        #expect(state.isWaitingForTap)
        #expect(run(state, seconds: 5) == paused)

        state = assembler.tapInRun(state)
        state = run(state, seconds: 1.5)
        #expect(state.lastOutcome?.result == .dodged)
        #expect(!state.isWaitingForTap)
    }

    @Test func waitForMeDucksForTheSloth() {
        var state = running(.sloth, assist: .waitForMe)
        state = run(state, seconds: 20)
        #expect(state.isWaitingForTap)

        state = assembler.tapInRun(state)
        state = run(state, seconds: 1.5)

        #expect(state.lastOutcome?.result == .dodged)
    }

    @Test func waitForMeDoesNotStopForGroundFood() {
        var state = running(.food, assist: .waitForMe)
        state = run(state, seconds: 20)

        #expect(!state.isWaitingForTap)
        #expect(state.lastOutcome?.result == .collected)
    }

    // MARK: Hints

    @Test func theNextThingIsAnnouncedAShortWhileBefore() {
        var state = running(.sloth)
        #expect(state.upcoming == nil)

        state = advance(state, untilArrival: 1.5)

        #expect(state.upcoming?.kind == .sloth)
        #expect(state.upcoming?.move == .duck)
    }

    // MARK: Finish

    @Test func runFinishesAtTheEndOfTheCourse() {
        var state = run(assembler.startRun(level: level(.food, at: 40, length: 100), assist: .standard), seconds: 3)
        state = assembler.tapInRun(state)
        state = run(state, seconds: 60)

        #expect(state.phase == .finished)
        #expect(state.distance == 100)
        #expect((state.finishTime ?? .zero) > .seconds(2))
        #expect((state.finishTime ?? .zero) < .seconds(10))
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
            #expect(level.length / (24.0 * 1.4) <= level.goldTime / .seconds(1))
        }
    }

    @Test func encountersAreInOrderAndInsideTheCourse() {
        for level in assembler.getLevels() {
            let positions = level.encounters.map(\.position)
            #expect(positions == positions.sorted())
            #expect(positions.allSatisfy { $0 > 0 && $0 < level.length })
        }
    }

    // MARK: Auto-hop

    private func autoHopRun(_ kind: EncounterKind, elevated: Bool = false) -> RunState {
        let course = Level(
            number: 1, length: 400, parTime: .seconds(30), goldTime: .seconds(20), starsToUnlock: 0,
            encounters: [Encounter(kind: kind, position: 120, isElevated: elevated)]
        )
        let state = assembler.startRun(level: course, assist: .standard, autoHop: true)
        return run(run(state, seconds: 3.5), seconds: 7)
    }

    @Test func autoHopJumpsOverATurtleWithoutATap() {
        #expect(autoHopRun(.turtle).lastOutcome?.result == .dodged)
    }

    @Test func autoHopJumpsOverASnailWithoutATap() {
        #expect(autoHopRun(.snail).lastOutcome?.result == .dodged)
    }

    @Test func autoHopDucksUnderASlothWithoutAHold() {
        #expect(autoHopRun(.sloth).lastOutcome?.result == .dodged)
    }

    @Test func autoHopLeavesBoostsToThePlayer() {
        #expect(autoHopRun(.treadmill).lastOutcome?.result == .collected)
        // Floating food needs a jump, which Auto-hop does not do.
        #expect(autoHopRun(.food, elevated: true).collected.isEmpty)
    }

    @Test func withoutAutoHopATurtleIsAHit() {
        let state = run(running(.turtle), seconds: 7)

        #expect(state.lastOutcome?.result == .hit)
    }
}
