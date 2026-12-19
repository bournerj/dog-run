import DesignSystem
import SettingsComponent
import SwiftUI

struct SettingsScreen: View {
    @State var viewModel: any SettingsViewModel

    var body: some View {
        let settings = viewModel.settings
        DSGroupedScreen {
            DSSection(header: SettingsStrings.soundAndTouch) {
                DSToggleRow(SettingsStrings.soundEffects, isOn: binding(\.soundEffects))
                DSToggleRow(SettingsStrings.music, isOn: binding(\.music))
                DSToggleRow(SettingsStrings.haptics, isOn: binding(\.haptics))
            }
            DSSection(header: SettingsStrings.accessibility, footer: SettingsStrings.autoHopNote) {
                NavigationLink {
                    TimingAssistScreen(viewModel: viewModel)
                } label: {
                    DSValueRow(SettingsStrings.timingAssist, value: SettingsStrings.assistName(settings.timingAssist))
                }
                .dsRowLinkStyle()
                DSToggleRow(SettingsStrings.autoHop, isOn: binding(\.autoHop))
                DSToggleRow(SettingsStrings.reduceMotion, isOn: binding(\.reduceMotion))
            }
            DSSection(header: SettingsStrings.appearance) {
                DSThemePicker(
                    SettingsStrings.theme,
                    choices: Theme.allCases.map {
                        DSThemeChoice(id: $0, look: SettingsStrings.themeLook($0), name: SettingsStrings.themeName($0))
                    },
                    selected: settings.theme
                ) { theme in
                    viewModel.change { $0.theme = theme }
                }
            }
        }
        .navigationTitle(Text(SettingsStrings.title))
        .onAppear { viewModel.load() }
    }

    private func binding(_ keyPath: WritableKeyPath<Settings, Bool>) -> Binding<Bool> {
        Binding(
            get: { viewModel.settings[keyPath: keyPath] },
            set: { value in viewModel.change { $0[keyPath: keyPath] = value } }
        )
    }
}
