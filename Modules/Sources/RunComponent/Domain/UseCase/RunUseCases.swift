// The public API of the run rules.

/// All the courses, in order.
public protocol GetLevels: Sendable {
    func callAsFunction() -> [Level]
}

/// Begins a run on a course, at the start of the 3-2-1 countdown.
public protocol StartRun: Sendable {
    /// `autoHop` makes the dog clear every slow-down by itself.
    func callAsFunction(level: Level, assist: TimingAssist, autoHop: Bool) -> RunState
}

extension StartRun {
    public func callAsFunction(level: Level, assist: TimingAssist) -> RunState {
        callAsFunction(level: level, assist: assist, autoHop: false)
    }
}

/// Moves a run forward by some seconds of play.
public protocol AdvanceRun: Sendable {
    func callAsFunction(_ state: RunState, by seconds: Double) -> RunState
}

/// The player's tap: the launch on GO, then a jump.
public protocol TapInRun: Sendable {
    func callAsFunction(_ state: RunState) -> RunState
}

/// The player starts or stops holding to duck.
public protocol DuckInRun: Sendable {
    func callAsFunction(_ state: RunState, isDucking: Bool) -> RunState
}
