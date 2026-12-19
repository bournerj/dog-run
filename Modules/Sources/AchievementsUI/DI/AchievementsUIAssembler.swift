import RewardsComponent
import SwiftUI

/// Builds the Achievements screen.
public struct AchievementsUIAssembler {
    private let getAchievements: any GetAchievements

    public init(getAchievements: any GetAchievements) {
        self.getAchievements = getAchievements
    }

    public func makeAchievementsScreen() -> some View {
        AchievementsScreen(viewModel: RealAchievementsViewModel(getAchievements: getAchievements))
    }
}
