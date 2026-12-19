protocol ProgressRepository: Sendable {
    func progress() -> Progress
    /// Saves a finished run and says what changed.
    func record(course: Int, time: Duration, stars: Int) -> RunRecord
}
