import Observation
import SettingsComponent

@Observable
final class RealSettingsViewModel: SettingsViewModel {
    private(set) var settings = Settings()

    @ObservationIgnored private let getSettings: any GetSettings
    @ObservationIgnored private let saveSettings: any SaveSettings
    /// Told after every change, so the app can apply it at once (such as the theme).
    @ObservationIgnored private let onChanged: (Settings) -> Void

    init(getSettings: any GetSettings, saveSettings: any SaveSettings, onChanged: @escaping (Settings) -> Void) {
        self.getSettings = getSettings
        self.saveSettings = saveSettings
        self.onChanged = onChanged
        settings = getSettings()
    }

    func load() {
        settings = getSettings()
    }

    func change(_ change: (inout Settings) -> Void) {
        var updated = settings
        change(&updated)
        guard updated != settings else { return }
        saveSettings(updated)
        // Read it back: saving may have changed more than was asked (a chosen assist).
        settings = getSettings()
        onChanged(settings)
    }
}
