struct ProgressDTO: Codable, Sendable, Equatable {
    struct Course: Codable, Sendable, Equatable {
        var bestMilliseconds: Int
        var stars: Int
    }

    /// Keyed by course number.
    var courses: [Int: Course] = [:]
}
