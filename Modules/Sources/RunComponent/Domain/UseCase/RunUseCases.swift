// The public API of the run rules.

/// All the courses, in order.
public protocol GetLevels: Sendable {
    func callAsFunction() -> [Level]
}

/// Begins a run on a course, at the start of the 3-2-1 countdown.
public protocol StartRun: Sendable {
    func callAsFunction(level: Level, assist: TimingAssist) -> RunState
}

/// Moves a run forward by some seconds of play.
public protocol AdvanceRun: Sendable {
    func callAsFunction(_ state: RunState, by seconds: Double) -> RunState
}

/// The player's one input: a tap.
public protocol TapInRun: Sendable {
    func callAsFunction(_ state: RunState) -> RunState
}
