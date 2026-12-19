/// How the light and dark appearance is chosen.
public enum Theme: String, Sendable, CaseIterable, Equatable {
    case system, light, dark
}

/// How forgiving the timing of a jump or duck is.
public enum AssistChoice: String, Sendable, CaseIterable, Equatable {
    case standard, wide, waitForMe
}

/// What the player has chosen in Settings.
public struct Settings: Sendable, Equatable {
    public var soundEffects = true
    public var music = true
    public var haptics = true
    public var timingAssist: AssistChoice = .standard
    /// False until the player picks a timing assist. Until then VoiceOver and
    /// Switch Control users are given "Wait for me".
    public var isTimingAssistChosen = false
    public var autoHop = false
    public var reduceMotion = false
    public var theme: Theme = .system

    public init() {}
}
