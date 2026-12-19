import CacheTest
import Testing
@testable import SettingsComponent

@Suite struct SettingsTests {
    private let sut = SettingsComponentAssembler(cacheProvider: TestCacheProvider())

    @Test func startsWithEverythingOnAndNothingChosen() {
        let settings = sut.getSettings()

        #expect(settings.soundEffects && settings.music && settings.haptics)
        #expect(!settings.autoHop && !settings.reduceMotion)
        #expect(settings.timingAssist == .standard)
        #expect(!settings.isTimingAssistChosen)
        #expect(settings.theme == .system)
    }

    @Test func savedChoicesComeBack() {
        var settings = Settings()
        settings.music = false
        settings.autoHop = true
        settings.theme = .dark
        sut.saveSettings(settings)

        let again = sut.getSettings()

        #expect(again.music == false)
        #expect(again.autoHop)
        #expect(again.theme == .dark)
    }

    @Test func choosingAnAssistIsRemembered() {
        var settings = Settings()
        settings.timingAssist = .wide
        sut.saveSettings(settings)

        let again = sut.getSettings()

        #expect(again.timingAssist == .wide)
        #expect(again.isTimingAssistChosen)
    }

    @Test func changingOtherSettingsDoesNotCountAsChoosingAnAssist() {
        var settings = Settings()
        settings.haptics = false
        sut.saveSettings(settings)

        #expect(!sut.getSettings().isTimingAssistChosen)
    }

    @Test func choosingStandardAfterAnotherAssistStaysChosen() {
        var settings = Settings()
        settings.timingAssist = .waitForMe
        sut.saveSettings(settings)
        settings = sut.getSettings()
        settings.timingAssist = .standard
        sut.saveSettings(settings)

        #expect(sut.getSettings().isTimingAssistChosen)
    }
}
