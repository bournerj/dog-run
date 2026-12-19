import Observation
import RewardsComponent

public protocol AchievementsViewModel: AnyObject, Observable {
    var achievements: [Achievement] { get }
    /// Reads the latest progress. The screen calls this each time it appears.
    func load()
}
