import Observation
import RewardsComponent

@Observable
final class RealAchievementsViewModel: AchievementsViewModel {
    private(set) var achievements: [Achievement]

    @ObservationIgnored private let getAchievements: any GetAchievements

    init(getAchievements: any GetAchievements) {
        self.getAchievements = getAchievements
        achievements = getAchievements()
    }

    func load() {
        achievements = getAchievements()
    }
}
