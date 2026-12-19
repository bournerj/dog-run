import CacheTest
import RewardsComponent
import Testing
@testable import AchievementsUI

@Suite struct RealAchievementsViewModelTests {
    private let components = RewardsComponentAssembler(cacheProvider: TestCacheProvider())

    @Test func listsEveryAchievement() {
        let sut = RealAchievementsViewModel(getAchievements: components.getAchievements)

        #expect(sut.achievements.map(\.id) == AchievementID.allCases)
    }

    @Test func loadPicksUpNewProgress() {
        let sut = RealAchievementsViewModel(getAchievements: components.getAchievements)
        #expect(sut.achievements.allSatisfy { !$0.isDone })

        _ = components.recordRunRewards(RunSummary(stars: 1, hitGoExactly: false, cheetahRides: 0, hops: 0))
        sut.load()

        #expect(sut.achievements.first { $0.id == .firstFinish }?.isDone == true)
    }
}
