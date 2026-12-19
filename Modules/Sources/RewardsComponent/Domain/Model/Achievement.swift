/// The things a player can earn bones for.
public enum AchievementID: String, CaseIterable, Sendable, Codable {
    case firstFinish
    case perfectLaunch
    case cheetahRider
    case slowpokeHopper

    /// How many times it has to happen.
    public var goal: Int {
        switch self {
        case .firstFinish: 1
        case .perfectLaunch: 5
        case .cheetahRider: 3
        case .slowpokeHopper: 50
        }
    }

    /// Bones given when the goal is reached.
    public var reward: Int {
        switch self {
        case .firstFinish: 20
        case .perfectLaunch: 30
        case .cheetahRider: 40
        case .slowpokeHopper: 50
        }
    }
}

public struct Achievement: Sendable, Equatable, Identifiable {
    public let id: AchievementID
    /// How far along, never more than the goal.
    public let progress: Int

    public init(id: AchievementID, progress: Int) {
        self.id = id
        self.progress = min(progress, id.goal)
    }

    public var goal: Int { id.goal }
    public var reward: Int { id.reward }
    public var isDone: Bool { progress >= goal }
    /// 0...1
    public var fraction: Double { Double(progress) / Double(goal) }
}

/// What happened in one finished run, as far as rewards care.
public struct RunSummary: Sendable, Equatable {
    public let stars: Int
    public let hitGoExactly: Bool
    public let cheetahRides: Int
    public let hops: Int

    public init(stars: Int, hitGoExactly: Bool, cheetahRides: Int, hops: Int) {
        self.stars = stars
        self.hitGoExactly = hitGoExactly
        self.cheetahRides = cheetahRides
        self.hops = hops
    }
}

/// What a finished run paid out.
public struct RunReward: Sendable, Equatable {
    /// Bones for finishing, by stars.
    public let runBones: Int
    /// Achievements completed by this run.
    public let completed: [AchievementID]

    public init(runBones: Int, completed: [AchievementID]) {
        self.runBones = runBones
        self.completed = completed
    }

    public var achievementBones: Int { completed.reduce(0) { $0 + $1.reward } }
    public var totalBones: Int { runBones + achievementBones }
}
