/// How forgiving the dodging is. Chosen in Settings; "Wait for me" is also
/// switched on the first time VoiceOver or Switch Control is running.
public enum TimingAssist: String, Sendable, Equatable, CaseIterable {
    /// The normal clearances.
    case standard
    /// Slow-downs are narrower and speed-ups wider, so near things still count.
    case wide
    /// The run pauses at each obstacle until the player does the right move.
    case waitForMe
}
