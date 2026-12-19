/// Everything the dog can meet on a course.
public enum EncounterKind: String, Sendable, Equatable, CaseIterable {
    // Slow-downs: jump over the ones on the ground, duck under the one overhead.
    case snail
    case turtle
    case sloth
    // Speed-ups: run into them.
    case food
    case treadmill
    case cheetah

    public var isSlowDown: Bool {
        switch self {
        case .snail, .turtle, .sloth: true
        case .food, .treadmill, .cheetah: false
        }
    }
}

/// What the player has to do to get past something.
public enum Move: Sendable, Equatable {
    /// Tap: leave the ground.
    case jump
    /// Hold: crouch low.
    case duck
}

/// How the launch tap on GO went.
public enum TapGrade: Sendable, Equatable {
    case perfect
    case good
    case miss
}

/// What happened when the dog reached something on the course.
public enum EncounterResult: Sendable, Equatable {
    /// A slow-down the dog got past without touching.
    case dodged
    /// A slow-down the dog ran into.
    case hit
    /// A speed-up the dog ran into.
    case collected
}
