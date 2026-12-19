// The public API of this component.

/// Every course's best time and stars.
public protocol GetProgress: Sendable {
    func callAsFunction() -> Progress
}

/// Saves a finished run: keeps the best time and the most stars.
public protocol RecordRunResult: Sendable {
    func callAsFunction(course: Int, time: Duration, stars: Int) -> RunRecord
}
