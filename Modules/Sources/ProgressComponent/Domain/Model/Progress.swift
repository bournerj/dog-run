/// What the player has achieved on one course.
public struct CourseProgress: Sendable, Equatable {
    public let bestTime: Duration
    public let stars: Int

    public init(bestTime: Duration, stars: Int) {
        self.bestTime = bestTime
        self.stars = stars
    }
}

/// What the player has achieved on every course they have finished.
public struct Progress: Sendable, Equatable {
    /// By course number.
    public let courses: [Int: CourseProgress]

    public init(courses: [Int: CourseProgress] = [:]) {
        self.courses = courses
    }

    public var totalStars: Int {
        courses.values.reduce(0) { $0 + $1.stars }
    }
}

/// What saving a finished run changed.
public struct RunRecord: Sendable, Equatable {
    /// The best time before this run, if the course had been finished.
    public let previousBest: Duration?
    public let isNewBest: Bool
    /// How much faster this run was than the previous best, when it was.
    public let improvement: Duration?
    /// The stars the course has now (never fewer than before).
    public let stars: Int

    public init(previousBest: Duration?, isNewBest: Bool, improvement: Duration?, stars: Int) {
        self.previousBest = previousBest
        self.isNewBest = isNewBest
        self.improvement = improvement
        self.stars = stars
    }
}
