struct TipsDTO: Codable, Sendable, Equatable {
    /// The tips the player has already been shown.
    var seen: Set<String> = []
}
