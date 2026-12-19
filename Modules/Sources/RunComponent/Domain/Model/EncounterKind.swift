/// Everything the dog can meet on a course.
public enum EncounterKind: String, Sendable, Equatable, CaseIterable {
    // Slow-downs: a perfect tap hops over them.
    case snail
    case turtle
    case sloth
    // Speed-ups.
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

/// How well a tap was timed against the closing ring.
public enum TapGrade: Sendable, Equatable {
    case perfect
    case good
    case miss
}
