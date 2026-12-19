import Foundation

/// The achievements, named. The raw values match the achievement ids, so a
/// screen can look its text up with the id's own raw value.
public enum DSAchievementKind: String, CaseIterable, Sendable {
    case firstFinish
    case perfectLaunch
    case cheetahRider
    case slowpokeHopper

    public var title: LocalizedStringResource {
        switch self {
        case .firstFinish: DSStrings.firstFinishTitle
        case .perfectLaunch: DSStrings.perfectLaunchTitle
        case .cheetahRider: DSStrings.cheetahRiderTitle
        case .slowpokeHopper: DSStrings.slowpokeHopperTitle
        }
    }

    /// What it asks of the player; `goal` is how many times.
    public func detail(goal: Int) -> LocalizedStringResource {
        switch self {
        case .firstFinish: DSStrings.firstFinishDetail
        case .perfectLaunch: DSStrings.perfectLaunchDetail(goal)
        case .cheetahRider: DSStrings.cheetahRiderDetail(goal)
        case .slowpokeHopper: DSStrings.slowpokeHopperDetail(goal)
        }
    }
}
