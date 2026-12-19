import DesignSystem
import Observation
import ProgressComponent
import RunComponent

@Observable
final class RealRunViewModel: RunViewModel {
    private(set) var state: RunScreenState

    @ObservationIgnored private let startRun: any StartRun
    @ObservationIgnored private let advanceRun: any AdvanceRun
    @ObservationIgnored private let tapInRun: any TapInRun
    @ObservationIgnored private let duckInRun: any DuckInRun
    @ObservationIgnored private let showTipOnce: any ShowTipOnce
    /// Whether each encounter (by index) gets a hint, decided when it first comes up.
    @ObservationIgnored private var tipDecisions: [Int: Bool] = [:]
    @ObservationIgnored private let level: Level
    @ObservationIgnored private let assist: TimingAssist
    @ObservationIgnored private let autoHop: Bool
    @ObservationIgnored private let onFinished: (RunState) -> Void
    @ObservationIgnored private let onQuit: () -> Void

    @ObservationIgnored private var stride = 0.0
    @ObservationIgnored private var pressAge = 0.0
    @ObservationIgnored private var isPressing = false
    @ObservationIgnored private var didDuck = false
    @ObservationIgnored private var didTapOnTouchDown = false
    @ObservationIgnored private var outcomeAge = 0.0
    /// Seconds since the dog crossed the line, so the finish is seen before Results.
    @ObservationIgnored private var sinceFinish: Double?
    @ObservationIgnored private var didReportFinish = false

    /// How long a result word stays up, and how long the finish is shown.
    static let outcomeSeconds = 0.9
    static let finishSeconds = 1.0
    /// A touch held this long is a duck rather than a jump.
    static let holdSeconds = 0.18

    init(
        level: Level,
        assist: TimingAssist,
        autoHop: Bool = false,
        startRun: any StartRun,
        advanceRun: any AdvanceRun,
        tapInRun: any TapInRun,
        duckInRun: any DuckInRun,
        showTipOnce: any ShowTipOnce,
        onFinished: @escaping (RunState) -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.level = level
        self.assist = assist
        self.autoHop = autoHop
        self.startRun = startRun
        self.advanceRun = advanceRun
        self.tapInRun = tapInRun
        self.duckInRun = duckInRun
        self.showTipOnce = showTipOnce
        self.onFinished = onFinished
        self.onQuit = onQuit
        state = RunScreenState(run: startRun(level: level, assist: assist, autoHop: autoHop))
        state.showsTutorial = showTipOnce(Self.tutorialTip)
        refresh()
    }

    /// The key the first-run card is remembered under.
    static let tutorialTip = "tutorial"

    func dismissTutorial() {
        state.showsTutorial = false
    }

    func tap() {
        guard !state.isPaused, !state.showsTutorial else { return }
        state.run = tapInRun(state.run)
        refresh()
    }

    func touchDown() {
        guard !state.isPaused, !state.showsTutorial else { return }
        pressAge = 0
        isPressing = true
        didDuck = false
        // Before the run starts a touch is the launch tap, and counts at once.
        didTapOnTouchDown = state.run.phase != .running
        if didTapOnTouchDown { tap() }
    }

    func touchUp() {
        guard isPressing else { return }
        isPressing = false
        if didDuck {
            state.run = duckInRun(state.run, isDucking: false)
            refresh()
        } else if !didTapOnTouchDown {
            tap()
        }
        didDuck = false
    }

    func pause() {
        guard state.run.phase != .finished else { return }
        if didDuck { state.run = duckInRun(state.run, isDucking: false) }
        isPressing = false
        didDuck = false
        state.isPaused = true
    }

    func resume() {
        state.isPaused = false
    }

    func restart() {
        stride = 0
        pressAge = 0
        isPressing = false
        didDuck = false
        outcomeAge = 0
        sinceFinish = nil
        didReportFinish = false
        lastShownSequence = 0
        state = RunScreenState(run: startRun(level: level, assist: assist, autoHop: autoHop))
        refresh()
    }

    func quit() {
        onQuit()
    }

    func advance(by seconds: Double) {
        guard !state.isPaused, !state.showsTutorial else { return }
        // A long gap (the app was in the background) must not jump the run.
        let seconds = min(seconds, 0.1)
        if isPressing, !didDuck, !didTapOnTouchDown {
            pressAge += seconds
            if pressAge >= Self.holdSeconds {
                didDuck = true
                state.run = duckInRun(state.run, isDucking: true)
            }
        }
        state.run = advanceRun(state.run, by: seconds)
        stride += seconds * pace
        if state.outcome != nil {
            outcomeAge += seconds
            if outcomeAge > Self.outcomeSeconds { state.outcome = nil }
        }
        if state.run.phase == .finished {
            sinceFinish = (sinceFinish ?? 0) + seconds
            if let sinceFinish, sinceFinish >= Self.finishSeconds, !didReportFinish {
                didReportFinish = true
                onFinished(state.run)
            }
        }
        refresh()
    }

    // MARK: Building the screen's state

    private var pace: Double {
        if state.run.isWaitingForTap { return 0 }
        return state.run.phase == .countdown ? 1 : state.run.speed
    }

    private func refresh() {
        let run = state.run
        if let latest = run.lastOutcome, latest.sequence != state.outcome?.sequence, latest.sequence != lastShownSequence {
            state.outcome = .init(sequence: latest.sequence, result: latest.result)
            lastShownSequence = latest.sequence
            outcomeAge = 0
        }
        state.prompt = prompt(for: run)
        state.scene = scene(for: run)
    }

    @ObservationIgnored private var lastShownSequence = 0

    private func prompt(for run: RunState) -> RunScreenState.Prompt? {
        if run.isWaitingForTap {
            let index = run.settledEncounters
            return .waiting(index < run.level.encounters.count ? run.level.encounters[index].move : nil)
        }
        if let remaining = run.rideRemaining { return .riding(secondsLeft: Int(remaining.rounded(.up))) }
        if let next = run.upcoming, showsTip(for: next, at: run.settledEncounters) {
            return .ahead(next.kind, isElevated: next.isElevated)
        }
        return nil
    }

    /// A hint only comes with the first of each kind of thing, then never again.
    private func showsTip(for next: RunState.Upcoming, at index: Int) -> Bool {
        if let decided = tipDecisions[index] { return decided }
        let tip = next.isElevated ? next.kind.rawValue + "_air" : next.kind.rawValue
        let isNew = showTipOnce(tip)
        tipDecisions[index] = isNew
        return isNew
    }

    private func scene(for run: RunState) -> DSRunSceneModel {
        return DSRunSceneModel(
            distance: run.distance,
            stride: stride,
            pace: run.phase == .finished ? 0 : pace,
            obstacles: run.level.encounters.enumerated().map { index, encounter in
                DSRunSceneModel.Obstacle(
                    kind: Self.sceneKind(encounter.kind),
                    position: encounter.position,
                    isGone: run.collected.contains(index) || encounter.position < run.distance - 8,
                    isElevated: encounter.isElevated
                )
            },
            finishPosition: run.level.length,
            height: run.height,
            isDucking: run.isDucking,
            isRidingCheetah: run.isRidingCheetah,
            showsStartTreadmill: true
        )
    }

    private static func sceneKind(_ kind: EncounterKind) -> DSRunSceneModel.ObstacleKind {
        switch kind {
        case .snail: .snail
        case .turtle: .turtle
        case .sloth: .sloth
        case .food: .food
        case .treadmill: .treadmill
        case .cheetah: .cheetah
        }
    }
}
