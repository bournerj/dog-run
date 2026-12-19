import Observation
import ProgressComponent
import RewardsComponent
import RunComponent

public struct ResultsState: Equatable {
    public enum Badge: Equatable {
        case newBest(improvement: Duration)
        case firstFinish
    }

    public enum Detail: Equatable {
        /// 1 star: beat `toBeat` for 2.
        case oneStar(toBeat: Duration)
        /// 2 stars: beat `toBeat` for 3.
        case twoStars(toBeat: Duration)
        case gold
    }

    public let time: Duration
    public let stars: Int
    public let badge: Badge?
    public let detail: Detail
    /// The course after this one, if it is open now.
    public let next: Level?
    /// What the run paid out in bones and achievements.
    public let reward: RunReward
}

public protocol ResultsViewModel: AnyObject, Observable {
    /// Nil until `load()` has saved the run.
    var state: ResultsState? { get }
    /// Saves the run and works out what to show. Safe to call more than once.
    func load()
    func next()
    func retry()
    func courses()
}
