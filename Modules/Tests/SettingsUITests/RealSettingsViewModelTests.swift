import CacheTest
import SettingsComponent
import Testing
@testable import SettingsUI

@Suite struct RealSettingsViewModelTests {
    private let components = SettingsComponentAssembler(cacheProvider: TestCacheProvider())

    private func makeSUT(onChanged: @escaping (Settings) -> Void = { _ in }) -> RealSettingsViewModel {
        RealSettingsViewModel(getSettings: components.getSettings, saveSettings: components.saveSettings, onChanged: onChanged)
    }

    @Test func showsWhatIsSaved() {
        var saved = Settings()
        saved.haptics = false
        components.saveSettings(saved)

        #expect(makeSUT().settings.haptics == false)
    }

    @Test func aChangeIsSavedAndReported() {
        var heard: [Theme] = []
        let sut = makeSUT { heard.append($0.theme) }

        sut.change { $0.theme = .dark }

        #expect(sut.settings.theme == .dark)
        #expect(components.getSettings().theme == .dark)
        #expect(heard == [.dark])
    }

    @Test func aChangeThatChangesNothingIsNotReported() {
        var count = 0
        let sut = makeSUT { _ in count += 1 }

        sut.change { $0.music = true }

        #expect(count == 0)
    }

    @Test func choosingAnAssistMarksItChosen() {
        let sut = makeSUT()

        sut.change { $0.timingAssist = .waitForMe }

        #expect(sut.settings.isTimingAssistChosen)
    }
}
