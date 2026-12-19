import Foundation

/// The rules of a run. All of them live here; the use cases just call it.
enum RunEngine {
    static func start(level: Level, assist: TimingAssist, autoHop: Bool) -> RunState {
        RunState(level: level, assist: assist, autoHop: autoHop)
    }

    // MARK: Time

    static func advance(_ state: RunState, by seconds: Double) -> RunState {
        guard state.phase != .finished, seconds > 0 else { return state }
        var state = state
        // Long frames (a pause, a hiccup) are cut into small steps so nothing
        // is skipped over: at full speed the dog covers over a metre in 1/30 s.
        var remaining = seconds
        while remaining > 0, state.phase != .finished {
            let step = min(remaining, 1.0 / 60)
            tick(&state, step)
            remaining -= step
        }
        return state
    }

    private static func tick(_ state: inout RunState, _ dt: Double) {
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
        updateBody(&state, dt)
        state.distance += RunTuning.baseSpeed * state.speed * dt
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

    /// Moves the dog's jump along and decides whether it is crouching.
    private static func updateBody(_ state: inout RunState, _ dt: Double) {
        if let progress = state.jumpProgress {
            let next = progress + dt / RunTuning.jumpSeconds
            if next >= 1 {
                state.jumpProgress = nil
                if state.bufferedJump != nil {
                    state.bufferedJump = nil
                    state.jumpProgress = 0
                }
            } else {
                state.jumpProgress = next
            }
        }
        if let buffered = state.bufferedJump {
            state.bufferedJump = buffered - dt > 0 ? buffered - dt : nil
        }
        if let remaining = state.autoDuckRemaining {
            state.autoDuckRemaining = remaining - dt > 0 ? remaining - dt : nil
        }
        state.isDucking = (state.wantsDuck || state.autoDuckRemaining != nil) && state.jumpProgress == nil
    }

    // MARK: Encounters

    /// Settles what the dog is touching, lets it past what it has cleared, and
    /// pauses in front of the next obstacle when asked to ("Wait for me").
    private static func settleEncounters(_ state: inout RunState) {
        while state.nextEncounter < state.level.encounters.count {
            let encounter = state.level.encounters[state.nextEncounter]
            if state.isRidingCheetah, encounter.kind != .cheetah {
                // Carried over; nothing happens.
                if state.distance > encounter.position { state.nextEncounter += 1; continue }
                return
            }
            let reach = RunTuning.reach(of: encounter.kind, assist: state.assist)
            if state.autoHop, encounter.kind.isSlowDown, let move = encounter.move,
               state.answeredWait != state.nextEncounter,
               state.timeToArrival(of: encounter) <= RunTuning.autoHopLead {
                // Auto-hop: the dog clears it without being asked.
                state.answeredWait = state.nextEncounter
                switch move {
                case .jump: if state.jumpProgress == nil { state.jumpProgress = 0 }
                case .duck: state.autoDuckRemaining = RunTuning.autoDuckSeconds
                }
            }
            if state.assist == .waitForMe, encounter.move != nil, state.answeredWait != state.nextEncounter,
               state.timeToArrival(of: encounter) <= RunTuning.waitLead,
               state.distance < encounter.position - reach {
                state.isWaitingForTap = true
                return
            }
            if state.distance < encounter.position - reach { return }
            if state.distance > encounter.position + reach {
                // Past it without touching it.
                settlePassed(&state, encounter)
                continue
            }
            // Touching it now.
            if touch(&state, encounter) { continue }
            return
        }
    }

    /// Checks the dog against what it is touching. Returns true if it is settled.
    private static func touch(_ state: inout RunState, _ encounter: Encounter) -> Bool {
        let airborne = state.isAirborne
        switch encounter.kind {
        case .snail, .turtle:
            guard !airborne else { return false }
            settle(&state, encounter, result: .hit)
        case .sloth:
            guard airborne || !state.isDucking else { return false }
            settle(&state, encounter, result: .hit)
        case .food:
            guard airborne == encounter.isElevated else { return false }
            settle(&state, encounter, result: .collected)
        case .treadmill, .cheetah:
            guard !airborne else { return false }
            settle(&state, encounter, result: .collected)
        }
        return true
    }

    private static func settlePassed(_ state: inout RunState, _ encounter: Encounter) {
        if encounter.kind.isSlowDown {
            settle(&state, encounter, result: .dodged)
        } else {
            // A speed-up the dog ran past: nothing happens.
            state.nextEncounter += 1
        }
    }

    private static func settle(_ state: inout RunState, _ encounter: Encounter, result: EncounterResult) {
        if result == .collected { state.collected.insert(state.nextEncounter) }
        if result == .dodged { state.dodgedCount += 1 }
        if result == .collected, encounter.kind == .cheetah { state.cheetahRides += 1 }
        state.nextEncounter += 1
        state.outcomeCount += 1
        state.lastOutcome = RunState.Outcome(sequence: state.outcomeCount, kind: encounter.kind, result: result)
        guard let effect = effect(of: encounter.kind, result: result) else { return }
        if encounter.kind == .cheetah {
            state.rideRemaining = effect.remaining
        }
        state.effects.append(effect)
    }

    /// The boost or slow-down a result gives. The numbers are the "Game design" page's.
    static func effect(of kind: EncounterKind, result: EncounterResult) -> RunState.Effect? {
        func make(_ delta: Double, _ seconds: Double) -> RunState.Effect { .init(delta: delta, remaining: seconds) }
        switch (kind, result) {
        case (_, .dodged): return nil
        case (.snail, .hit): return make(-0.20, 2)
        case (.turtle, .hit): return make(-0.30, 3)
        case (.sloth, .hit): return make(-0.45, 4)
        case (.food, .collected): return make(0.30, 3)
        case (.treadmill, .collected): return make(0.40, 6)
        case (.cheetah, .collected): return make(1.0, 5)
        default: return nil
        }
    }

    // MARK: Input

    /// The player taps: the launch on GO, then jumps.
    static func tap(_ state: RunState) -> RunState {
        var state = state
        switch state.phase {
        case .finished: break
        case .countdown, .running:
            if state.launch == nil, state.clock >= RunTuning.launchEarliest {
                settleLaunch(&state, tappedAt: state.clock)
                return state
            }
            guard state.phase == .running else { return state }
            if state.isWaitingForTap {
                answerWait(&state)
            } else if state.jumpProgress == nil {
                state.jumpProgress = 0
                state.isDucking = false
            } else if state.jumpProgress.map({ $0 > 0.5 }) == true {
                // Close to landing: jump again as soon as the dog lands.
                state.bufferedJump = RunTuning.jumpBuffer
            }
        }
        return state
    }

    /// The player starts or stops holding to duck.
    static func setDucking(_ state: RunState, _ isDucking: Bool) -> RunState {
        var state = state
        guard state.phase != .finished else { return state }
        state.wantsDuck = isDucking
        state.isDucking = isDucking && state.jumpProgress == nil && state.phase == .running
        if isDucking, state.isWaitingForTap { answerWait(&state) }
        return state
    }

    /// "Wait for me": the dog does the move the obstacle needs, then runs on.
    private static func answerWait(_ state: inout RunState) {
        guard state.nextEncounter < state.level.encounters.count else {
            state.isWaitingForTap = false
            return
        }
        let encounter = state.level.encounters[state.nextEncounter]
        state.isWaitingForTap = false
        state.answeredWait = state.nextEncounter
        switch encounter.move {
        case .jump?: state.jumpProgress = 0
        case .duck?: state.autoDuckRemaining = RunTuning.autoDuckSeconds
        case nil: break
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
