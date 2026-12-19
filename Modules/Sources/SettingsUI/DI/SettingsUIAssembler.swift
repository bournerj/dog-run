import SettingsComponent
import SwiftUI

/// Builds Settings and Timing assist. `onChanged` hears every change, so the
/// app can apply it straight away.
public struct SettingsUIAssembler {
    private let getSettings: any GetSettings
    private let saveSettings: any SaveSettings

    public init(getSettings: any GetSettings, saveSettings: any SaveSettings) {
        self.getSettings = getSettings
        self.saveSettings = saveSettings
    }

    public func makeSettingsScreen(onChanged: @escaping (Settings) -> Void) -> some View {
        SettingsScreen(viewModel: RealSettingsViewModel(
            getSettings: getSettings,
            saveSettings: saveSettings,
            onChanged: onChanged
        ))
    }
}
