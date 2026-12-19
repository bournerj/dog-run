import DesignSystem
import SettingsComponent
import SwiftUI

struct TimingAssistScreen: View {
    let viewModel: any SettingsViewModel

    var body: some View {
        DSGroupedScreen {
            DSSection(footer: SettingsStrings.assistNote) {
                ForEach(AssistChoice.allCases, id: \.self) { choice in
                    DSOptionRow(
                        SettingsStrings.assistName(choice),
                        detail: SettingsStrings.assistDetail(choice),
                        isSelected: viewModel.settings.timingAssist == choice
                    ) {
                        viewModel.change { $0.timingAssist = choice }
                    }
                }
            }
        }
        .navigationTitle(Text(SettingsStrings.timingAssist))
    }
}
