/// The rules of a run. All of them live here; the use cases just call it.
enum RunEngine {
    static func start(level: Level, assist: TimingAssist) -> RunState {
        RunState(level: level, assist: assist)
    }

    // MARK: Time

    static func advance(_ state: RunState, by seconds: Double) -> RunState {
        guard state.phase != .finished, seconds > 0 else { return state }
        var state = state
        // Long frames (a pause, a hiccup) are cut into small steps so nothing
        // is skipped over.
        var remaining = seconds
        while remaining > 0, state.phase != .finished {
            let step = min(remaining, 1.0 / 30)
            tick(&state, step)
            remaining -= step
        }
        return state
    }

    private static func tick(_ state: inout RunState, _ dt: Double) {
        if let sinceTap = state.sinceTap {
            state.sinceTap = sinceTap + dt > 1 ? nil : sinceTap + dt
        }
        let wasCountingDown = state.clock < 0
        if state.isWaitingForTap { return }

        state.clock += dt
        if wasCountingDown, state.clock >= 0 { state.phase = .running }

        // A launch not tapped in time counts as no tap.
        if state.launch == nil, state.clock > RunTuning.launchPerfectWindow {
            settleLaunch(&state, tappedAt: nil)
        }
        guard state.phase == .running else { return }

        updateEffects(&state, dt)
        let metres = RunTuning.baseSpeed * state.speed * dt
        state.distance += metres
        updateRide(&state, dt)
        settleEncounters(&state)

        if state.distance >= state.level.length {
            let overshoot = (state.distance - state.level.length) / (RunTuning.baseSpeed * max(state.speed, RunTuning.speedFloor))
            state.distance = state.level.length
            state.phase = .finished
            state.finishTime = .seconds(max(0, state.clock - overshoot))
        }
    }

    private static func updateEffects(_ state: inout RunState, _ dt: Double) {
        for index in state.effects.indices { state.effects[index].remaining -= dt }
        state.effects.removeAll { $0.remaining <= 0 }
        let total = state.effects.reduce(0.0) { sum, effect in
            sum + effect.delta * min(1, effect.remaining / RunTuning.fadeOut)
        }
        let target = min(RunTuning.speedCeiling, max(RunTuning.speedFloor, 1 + total))
        state.speed += (target - state.speed) * min(1, dt * RunTuning.speedEasing)
    }

    private static func updateRide(_ state: inout RunState, _ dt: Double) {
        guard let rideRemaining = state.rideRemaining else { return }
        state.rideRemaining = rideRemaining - dt > 0 ? rideRemaining - dt : nil
    }

    // MARK: Encounters

    private static func windows(_ state: RunState) -> (perfect: Double, good: Double) {
        let scale = state.assist == .wide ? RunTuning.wideScale : 1
        return (RunTuning.perfectWindow * scale, RunTuning.goodWindow * scale)
    }

    /// Settles every encounter the dog has passed without a tap, skips the ones
    /// a cheetah carries it over, and pauses at the next one when asked to.
    private static func settleEncounters(_ state: inout RunState) {
        let window = windows(state)
        while state.nextEncounter < state.level.encounters.count {
            let encounter = state.level.encounters[state.nextEncounter]
            let arrival = state.timeToArrival(of: encounter)
            if state.isRidingCheetah, encounter.kind != .cheetah {
                // Carried over; nothing happens.
                if arrival <= 0 { state.nextEncounter += 1; continue }
                return
            }
            if state.assist == .waitForMe {
                if arrival <= window.perfect { state.isWaitingForTap = true }
                return
            }
            if arrival < -window.good {
                settle(&state, encounter, grade: .miss)
                continue
            }
            return
        }
    }

    // MARK: Taps

    static func tap(_ state: RunState) -> RunState {
        var state = state
        switch state.phase {
        case .finished: break
        case .countdown, .running:
            if state.launch == nil, state.clock >= RunTuning.launchEarliest {
                settleLaunch(&state, tappedAt: state.clock)
                state.sinceTap = 0
                return state
            }
            guard state.phase == .running else { return state }
            tapEncounter(&state)
        }
        return state
    }

    private static func tapEncounter(_ state: inout RunState) {
        state.sinceTap = 0
        guard state.nextEncounter < state.level.encounters.count, !state.isRidingCheetah else { return }
        let encounter = state.level.encounters[state.nextEncounter]
        if state.isWaitingForTap {
            state.isWaitingForTap = false
            settle(&state, encounter, grade: .perfect)
            return
        }
        let arrival = state.timeToArrival(of: encounter)
        guard arrival <= RunTuning.ringLead else { return }
        let window = windows(state)
        let offset = abs(arrival)
        let grade: TapGrade = offset <= window.perfect ? .perfect : offset <= window.good ? .good : .miss
        settle(&state, encounter, grade: grade)
    }

    private static func settle(_ state: inout RunState, _ encounter: Encounter, grade: TapGrade) {
        state.nextEncounter += 1
        state.outcomeCount += 1
        state.lastOutcome = RunState.Outcome(sequence: state.outcomeCount, kind: encounter.kind, grade: grade)
        guard let effect = effect(of: encounter.kind, grade: grade) else { return }
        if encounter.kind == .cheetah {
            state.rideRemaining = effect.remaining
        }
        state.effects.append(effect)
    }

    /// The boost or slow-down a grade gives. The numbers are the "Game design" page's.
    static func effect(of kind: EncounterKind, grade: TapGrade) -> RunState.Effect? {
        func make(_ delta: Double, _ seconds: Double) -> RunState.Effect { .init(delta: delta, remaining: seconds) }
        switch (kind, grade) {
        case (.snail, .perfect), (.turtle, .perfect), (.sloth, .perfect): return nil
        case (.snail, .good): return make(-0.10, 1)
        case (.snail, .miss): return make(-0.20, 2)
        case (.turtle, .good): return make(-0.15, 1.5)
        case (.turtle, .miss): return make(-0.30, 3)
        case (.sloth, .good): return make(-0.22, 2)
        case (.sloth, .miss): return make(-0.45, 4)
        case (.food, .perfect): return make(0.30, 3)
        case (.food, .good): return make(0.20, 2)
        case (.food, .miss): return make(0.10, 2)
        case (.treadmill, .perfect): return make(0.40, 6)
        case (.treadmill, .good): return make(0.40, 4)
        case (.treadmill, .miss): return make(0.20, 2)
        case (.cheetah, .perfect), (.cheetah, .good): return make(1.0, 5)
        case (.cheetah, .miss): return nil
        }
    }

    private static func settleLaunch(_ state: inout RunState, tappedAt time: Double?) {
        let grade: TapGrade
        let delta: Double
        if let time, abs(time) <= RunTuning.launchPerfectWindow {
            grade = .perfect
            delta = 0.5
        } else if time != nil {
            grade = .good  // too early: +10% only
            delta = 0.1
        } else {
            grade = .miss  // no tap: +25%
            delta = 0.25
        }
        state.launch = grade
        state.tappedLaunchAt = time
        state.effects.append(.init(delta: delta, remaining: 3))
    }
}
