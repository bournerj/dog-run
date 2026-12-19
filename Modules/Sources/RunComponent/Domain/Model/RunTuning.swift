/// Every number that shapes how a run feels, in one place so it can be tuned.
/// They match the "Game design" page of the design file.
enum RunTuning {
    /// Metres per second at 100% speed.
    static let baseSpeed = 8.0
    static let speedFloor = 0.4
    static let speedCeiling = 2.0
    /// How fast the shown speed catches up with the target, per second.
    static let speedEasing = 5.0
    /// Boosts and slow-downs fade out over their last stretch.
    static let fadeOut = 0.6

    static let countdownSeconds = 3.0
    /// The ring of an encounter starts closing this long before the dog arrives.
    static let ringLead = 1.2
    static let perfectWindow = 0.15
    static let goodWindow = 0.40
    static let wideScale = 1.5

    /// A tap this close to GO is a perfect launch.
    static let launchPerfectWindow = 0.2
    /// An earlier tap than this counts as no tap at all.
    static let launchEarliest = -1.0
}
