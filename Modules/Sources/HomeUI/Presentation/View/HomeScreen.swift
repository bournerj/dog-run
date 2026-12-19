import DesignSystem
import SwiftUI

struct HomeScreen: View {
    let onPlay: () -> Void
    let onSettings: () -> Void

    var body: some View {
        DSSceneScreen(scene: .idle) {
            DSTitleBlock(title: HomeStrings.title, subtitle: HomeStrings.subtitle)
        } panel: {
            DSPrimaryButton(HomeStrings.play, action: onPlay)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                DSIconButton(.settings, label: HomeStrings.settingsButton, action: onSettings)
            }
        }
    }
}
