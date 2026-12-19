/// Every number that shapes how a run feels, in one place so it can be tuned.
/// They match the "Game design" page of the design file.
enum RunTuning {
    /// Metres per second at 100% speed.
    static let baseSpeed = 24.0
    static let speedFloor = 0.4
    static let speedCeiling = 2.0
    /// How fast the shown speed catches up with the target, per second.
    static let speedEasing = 5.0
    /// Boosts and slow-downs fade out over their last stretch.
    static let fadeOut = 0.6

    static let countdownSeconds = 3.0

    /// A tap this close to GO is a perfect launch.
    static let launchPerfectWindow = 0.2
    /// An earlier tap than this counts as no tap at all.
    static let launchEarliest = -1.0

    /// How long a jump lasts, from take-off to landing.
    /// How long before reaching a slow-down Auto-hop starts the move, so the
    /// dog is at the top of its jump as it passes.
    static let autoHopLead = 0.3
    static let jumpSeconds = 0.62
    /// The dog counts as in the air above this share of the jump's height.
    static let airborneHeight = 0.35
    /// A tap this soon before landing is kept and jumps as soon as the dog lands.
    static let jumpBuffer = 0.12
    /// How long "Wait for me" ducks for, once the player acts.
    static let autoDuckSeconds = 0.9
    /// "Wait for me" stops the dog this long before an obstacle.
    static let waitLead = 0.3
    /// How far ahead the hint for the next thing shows.
    static let promptLead = 2.2

    /// Half the length of the stretch where the dog and a thing touch, in metres.
    static func reach(of kind: EncounterKind) -> Double {
        switch kind {
        case .snail: 0.55
        case .turtle: 0.85
        case .sloth: 0.8
        case .food: 1.0
        case .treadmill: 1.6
        case .cheetah: 1.3
        }
    }

    /// "Wide" makes slow-downs easier to dodge and speed-ups easier to reach.
    static func reach(of kind: EncounterKind, assist: TimingAssist) -> Double {
        guard assist == .wide else { return reach(of: kind) }
        return kind.isSlowDown ? reach(of: kind) * 0.6 : reach(of: kind) * 1.5
    }
}
