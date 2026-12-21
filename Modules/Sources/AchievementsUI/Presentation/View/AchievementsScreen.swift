import DesignSystem
import RewardsComponent
import SwiftUI

struct AchievementsScreen: View {
    @State var viewModel: any AchievementsViewModel

    var body: some View {
        DSGroupedScreen {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: DSSize.achievementCardMin), spacing: DSSpacing.s)], spacing: DSSpacing.s) {
                ForEach(Array(viewModel.achievements.enumerated()), id: \.element.id) { index, achievement in
                    card(achievement, tint: index.isMultiple(of: 2) ? .gold : .blue)
                }
            }
        }
        .navigationTitle(Text(AchievementsStrings.title))
        .navigationBarTitleDisplayMode(.inline)
        .task { viewModel.load() }
    }

    @ViewBuilder
    private func card(_ achievement: Achievement, tint: DSAchievementCard.Tint) -> some View {
        if let kind = DSAchievementKind(rawValue: achievement.id.rawValue) {
            DSAchievementCard(
                title: kind.title,
                status: achievement.isDone
                    ? AchievementsStrings.done(achievement.reward)
                    : AchievementsStrings.progress(achievement.progress, achievement.goal),
                detail: kind.detail(goal: achievement.goal),
                fraction: achievement.fraction,
                isDone: achievement.isDone,
                tint: tint
            )
        }
    }
}
