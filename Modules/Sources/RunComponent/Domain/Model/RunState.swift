import Foundation


/// Everything about a run at one moment. It is a plain value: the use cases
/// `StartRun`, `AdvanceRun`, `TapInRun` and `DuckInRun` produce the next one.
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
        public let result: EncounterResult
    }

    /// The next thing on the course, once it is close enough to warn about.
    public struct Upcoming: Sendable, Equatable {
        public let kind: EncounterKind
        public let isElevated: Bool
        public let move: Move?
        public let secondsAway: Double
    }

    public let level: Level
    public let assist: TimingAssist
    /// Whether the dog clears every slow-down by itself.
    public let autoHop: Bool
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
    /// How far through a jump the dog is, 0 at take-off to 1 at landing.
    public internal(set) var jumpProgress: Double?
    /// Whether the dog is crouching.
    public internal(set) var isDucking = false
    /// Waiting for the right move at an obstacle ("Wait for me").
    public internal(set) var isWaitingForTap = false
    public internal(set) var finishTime: Duration?
    /// Which encounters (by index in the course) the dog ran into and used up.
    public internal(set) var collected: Set<Int> = []

    /// Slow-downs the dog got past, for achievements.
    public internal(set) var dodgedCount = 0
    /// Cheetahs the dog caught a ride on, for achievements.
    public internal(set) var cheetahRides = 0

    var effects: [Effect] = []
    /// Index of the next encounter that has not been settled.
    var nextEncounter = 0
    var tappedLaunchAt: Double?
    var outcomeCount = 0
    /// The player is holding to duck, even if the dog is in the air for now.
    var wantsDuck = false
    /// "Wait for me" is ducking for the player.
    var autoDuckRemaining: Double?
    /// A tap just before landing, kept for the landing.
    var bufferedJump: Double?
    /// The encounter the Wait for me pause was already answered for.
    var answeredWait: Int?

    init(level: Level, assist: TimingAssist, autoHop: Bool = false) {
        self.level = level
        self.assist = assist
        self.autoHop = autoHop
    }

    /// What happened in the run that achievements count.
    public var highlights: RunHighlights {
        RunHighlights(hitGoExactly: launch == .perfect, cheetahRides: cheetahRides, hops: dodgedCount)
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

    /// How high the dog is, 0 on the ground up to 1 at the top of a jump.
    public var height: Double {
        guard let jumpProgress else { return 0 }
        return sin(.pi * jumpProgress)
    }

    /// Whether the dog is far enough off the ground to clear a low obstacle.
    public var isAirborne: Bool {
        height >= RunTuning.airborneHeight
    }

    public var upcoming: Upcoming? {
        guard phase == .running, nextEncounter < level.encounters.count, !isRidingCheetah else { return nil }
        let encounter = level.encounters[nextEncounter]
        let away = timeToArrival(of: encounter)
        guard away <= RunTuning.promptLead else { return nil }
        return Upcoming(kind: encounter.kind, isElevated: encounter.isElevated, move: encounter.move, secondsAway: max(0, away))
    }

    func timeToArrival(of encounter: Encounter) -> Double {
        (encounter.position - distance) / (RunTuning.baseSpeed * max(speed, RunTuning.speedFloor))
    }
}

/// The parts of a run that count towards achievements.
public struct RunHighlights: Sendable, Equatable {
    public let hitGoExactly: Bool
    public let cheetahRides: Int
    public let hops: Int

    public init(hitGoExactly: Bool = false, cheetahRides: Int = 0, hops: Int = 0) {
        self.hitGoExactly = hitGoExactly
        self.cheetahRides = cheetahRides
        self.hops = hops
    }
}
