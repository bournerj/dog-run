protocol TipsRepository: Sendable {
    /// True the first time it is asked about a tip, and remembers that it was.
    func showOnce(_ tip: String) -> Bool
}
