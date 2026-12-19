/// How forgiving the tap timing is. Chosen in Settings; "Wait for me" is also
/// switched on the first time VoiceOver or Switch Control is running.
public enum TimingAssist: String, Sendable, Equatable, CaseIterable {
    /// The normal timing window.
    case standard
    /// A window 50% wider; a near miss counts as good.
    case wide
    /// The run pauses at each encounter until the player taps.
    case waitForMe
}
