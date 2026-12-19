// The public API of this component.

/// What the player has chosen in Settings.
public protocol GetSettings: Sendable {
    func callAsFunction() -> Settings
}

/// Saves the player's choices.
public protocol SaveSettings: Sendable {
    func callAsFunction(_ settings: Settings)
}
