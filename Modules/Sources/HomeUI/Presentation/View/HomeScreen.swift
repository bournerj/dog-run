import DesignSystem
import SwiftUI

struct HomeScreen: View {
    let onPlay: () -> Void
    let onShop: () -> Void
    let onSettings: () -> Void
    let onAchievements: () -> Void

    var body: some View {
        DSSceneScreen(scene: .idle) {
            DSTitleBlock(title: HomeStrings.title, subtitle: HomeStrings.subtitle)
        } panel: {
            DSPrimaryButton(HomeStrings.play, action: onPlay)
            HStack(spacing: DSSpacing.s) {
                DSSecondaryButton(HomeStrings.shopButton, action: onShop)
                DSSecondaryButton(HomeStrings.settingsButton, action: onSettings)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                DSIconButton(.achievements, label: HomeStrings.achievementsButton, action: onAchievements)
            }
        }
    }
}
