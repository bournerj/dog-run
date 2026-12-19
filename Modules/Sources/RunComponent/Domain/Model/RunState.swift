/// Everything about a run at one moment. It is a plain value: the use cases
/// `StartRun`, `AdvanceRun` and `TapInRun` produce the next one.
public struct RunState: Sendable, Equatable {
    public enum Phase: Sendable, Equatable {
        /// 3-2-1 and then GO. Time is negative until GO.
        case countdown
        case running
        case finished
    }

    /// A boost or slow-down that is still working.
    struct Effect: Sendable, Equatable {
        /// +0.4 is a 40% boost, -0.2 a 20% slow-down.
        let delta: Double
        var remaining: Double
    }

    /// What happened at an encounter, for the screen to react to.
    public struct Outcome: Sendable, Equatable {
        /// Counts up with every outcome so the screen can tell a new one.
        public let sequence: Int
        public let kind: EncounterKind
        public let grade: TapGrade
    }

    public let level: Level
    public let assist: TimingAssist
    public internal(set) var phase: Phase = .countdown
    /// Seconds since GO. Negative while counting down.
    public internal(set) var clock: Double = -RunTuning.countdownSeconds
    public internal(set) var distance: Distance = 0
    /// The speed now, as a multiple of the normal speed: 1.0 is 100%.
    public internal(set) var speed: Double = 1
    /// How the launch went, once it is decided.
    public internal(set) var launch: TapGrade?
    public internal(set) var lastOutcome: Outcome?
    /// Seconds of the cheetah ride left, while riding.
    public internal(set) var rideRemaining: Double?
    /// Set when the player tapped, for the dog's hop. Seconds since the tap.
    public internal(set) var sinceTap: Double?
    /// Waiting for a tap at an encounter ("Wait for me").
    public internal(set) var isWaitingForTap = false
    public internal(set) var finishTime: Duration?

    var effects: [Effect] = []
    /// Index of the next encounter that has not been settled.
    var nextEncounter = 0
    var tappedLaunchAt: Double?
    var outcomeCount = 0

    init(level: Level, assist: TimingAssist) {
        self.level = level
        self.assist = assist
    }

    /// How many encounters are done with, in course order.
    public var settledEncounters: Int { nextEncounter }

    /// Time on the clock for the HUD, zero until GO.
    public var elapsed: Duration {
        .seconds(max(0, clock))
    }

    /// 0...1 of the course.
    public var progress: Double {
        min(1, distance / level.length)
    }

    /// The whole seconds left before GO (3, 2, 1), or nil from GO on.
    public var countdownNumber: Int? {
        clock < 0 ? Int((-clock).rounded(.up)) : nil
    }

    /// Whether GO is showing and a launch tap would still count.
    public var isLaunchWindowOpen: Bool {
        launch == nil && clock >= RunTuning.launchEarliest && clock <= RunTuning.launchPerfectWindow
    }

    public var isRidingCheetah: Bool {
        rideRemaining != nil
    }

    /// An encounter whose ring is closing, with how far it has closed (0...1).
    public struct Ring: Sendable, Equatable {
        public let kind: EncounterKind
        public let progress: Double
    }

    public var ring: Ring? {
        guard phase == .running, nextEncounter < level.encounters.count, !isRidingCheetah else { return nil }
        let encounter = level.encounters[nextEncounter]
        let arrival = timeToArrival(of: encounter)
        guard arrival <= RunTuning.ringLead else { return nil }
        return Ring(kind: encounter.kind, progress: min(1, max(0, 1 - arrival / RunTuning.ringLead)))
    }

    func timeToArrival(of encounter: Encounter) -> Double {
        (encounter.position - distance) / (RunTuning.baseSpeed * max(speed, RunTuning.speedFloor))
    }
}
