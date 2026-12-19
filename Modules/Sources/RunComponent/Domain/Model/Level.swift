/// One course: how long it is, what is on it and the times for its stars.
public struct Level: Sendable, Equatable, Identifiable {
    /// 1 for the first course. Also what progress is saved under.
    public let number: Int
    public let length: Distance
    public let parTime: Duration
    public let goldTime: Duration
    /// Stars the player must have earned in total before this course opens.
    public let starsToUnlock: Int
    public let encounters: [Encounter]

    public var id: Int { number }

    public init(
        number: Int,
        length: Distance,
        parTime: Duration,
        goldTime: Duration,
        starsToUnlock: Int,
        encounters: [Encounter]
    ) {
        self.number = number
        self.length = length
        self.parTime = parTime
        self.goldTime = goldTime
        self.starsToUnlock = starsToUnlock
        self.encounters = encounters
    }

    /// 1 star for finishing, 2 for beating par, 3 for beating gold.
    public func stars(for time: Duration) -> Int {
        if time <= goldTime { return 3 }
        if time <= parTime { return 2 }
        return 1
    }

    public func isUnlocked(totalStars: Int) -> Bool {
        totalStars >= starsToUnlock
    }
}

/// A distance along a course, in metres.
public typealias Distance = Double

public struct Encounter: Sendable, Equatable {
    public let kind: EncounterKind
    /// Where it is on the course, in metres from the start.
    public let position: Distance
    /// Food can float in the air; the dog must jump to get it. Everything else
    /// sits on the ground, except the sloth, which hangs overhead.
    public let isElevated: Bool

    public init(kind: EncounterKind, position: Distance, isElevated: Bool = false) {
        self.kind = kind
        self.position = position
        self.isElevated = isElevated && kind == .food
    }

    /// The move that gets the dog past or onto this, if it needs one.
    public var move: Move? {
        switch kind {
        case .snail, .turtle: .jump
        case .sloth: .duck
        case .food: isElevated ? .jump : nil
        case .treadmill, .cheetah: nil
        }
    }
}
