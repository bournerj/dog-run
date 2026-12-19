import DesignSystem
import Observation
import RunComponent

@Observable
final class RealRunViewModel: RunViewModel {
    private(set) var state: RunScreenState

    @ObservationIgnored private let startRun: any StartRun
    @ObservationIgnored private let advanceRun: any AdvanceRun
    @ObservationIgnored private let tapInRun: any TapInRun
    @ObservationIgnored private let level: Level
    @ObservationIgnored private let assist: TimingAssist
    @ObservationIgnored private let onFinished: (RunState) -> Void
    @ObservationIgnored private let onQuit: () -> Void

    @ObservationIgnored private var stride = 0.0
    @ObservationIgnored private var outcomeAge = 0.0
    /// Seconds since the dog crossed the line, so the finish is seen before Results.
    @ObservationIgnored private var sinceFinish: Double?
    @ObservationIgnored private var didReportFinish = false

    /// How long a result word stays up, and how long the finish is shown.
    static let outcomeSeconds = 0.9
    static let finishSeconds = 1.0
    static let hopSeconds = 0.5

    init(
        level: Level,
        assist: TimingAssist,
        startRun: any StartRun,
        advanceRun: any AdvanceRun,
        tapInRun: any TapInRun,
        onFinished: @escaping (RunState) -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.level = level
        self.assist = assist
        self.startRun = startRun
        self.advanceRun = advanceRun
        self.tapInRun = tapInRun
        self.onFinished = onFinished
        self.onQuit = onQuit
        state = RunScreenState(run: startRun(level: level, assist: assist))
        refresh()
    }

    func tap() {
        guard !state.isPaused else { return }
        state.run = tapInRun(state.run)
        refresh()
    }

    func pause() {
        guard state.run.phase != .finished else { return }
        state.isPaused = true
    }

    func resume() {
        state.isPaused = false
    }

    func restart() {
        stride = 0
        outcomeAge = 0
        sinceFinish = nil
        didReportFinish = false
        lastShownSequence = 0
        state = RunScreenState(run: startRun(level: level, assist: assist))
        refresh()
    }

    func quit() {
        onQuit()
    }

    func advance(by seconds: Double) {
        guard !state.isPaused else { return }
        // A long gap (the app was in the background) must not jump the run.
        let seconds = min(seconds, 0.1)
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
            state.outcome = .init(sequence: latest.sequence, grade: latest.grade)
            lastShownSequence = latest.sequence
            outcomeAge = 0
        }
        state.prompt = prompt(for: run)
        state.scene = scene(for: run)
    }

    @ObservationIgnored private var lastShownSequence = 0

    private func prompt(for run: RunState) -> RunScreenState.Prompt? {
        if run.isWaitingForTap { return .waiting }
        if let remaining = run.rideRemaining { return .riding(secondsLeft: Int(remaining.rounded(.up))) }
        if let ring = run.ring { return .ahead(ring.kind) }
        return nil
    }

    private func scene(for run: RunState) -> DSRunSceneModel {
        let hop = run.sinceTap.flatMap { $0 < Self.hopSeconds ? $0 / Self.hopSeconds : nil }
        return DSRunSceneModel(
            distance: run.distance,
            stride: stride,
            pace: run.phase == .finished ? 0 : pace,
            obstacles: run.level.encounters.enumerated().map { index, encounter in
                let settled = index < run.settledEncounters
                let consumed = settled && (encounter.kind == .food || encounter.kind == .cheetah)
                return DSRunSceneModel.Obstacle(
                    kind: Self.sceneKind(encounter.kind),
                    position: encounter.position,
                    isGone: consumed || encounter.position < run.distance - 8
                )
            },
            finishPosition: run.level.length,
            hop: hop,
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
