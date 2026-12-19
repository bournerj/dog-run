// The public API of this component.

/// Every course's best time and stars.
public protocol GetProgress: Sendable {
    func callAsFunction() -> Progress
}

/// Saves a finished run: keeps the best time and the most stars.
public protocol RecordRunResult: Sendable {
    func callAsFunction(course: Int, time: Duration, stars: Int) -> RunRecord
}

/// Hints on the Run screen are shown the first time something appears and
/// never again. Says whether `tip` is new, and remembers it has been shown.
public protocol ShowTipOnce: Sendable {
    func callAsFunction(_ tip: String) -> Bool
}
