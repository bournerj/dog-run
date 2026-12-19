import DesignSystem
import Foundation
import SettingsComponent

extension SettingsStrings {
    static func assistName(_ choice: AssistChoice) -> LocalizedStringResource {
        switch choice {
        case .standard: assistStandard
        case .wide: assistWide
        case .waitForMe: assistWaitForMe
        }
    }

    static func assistDetail(_ choice: AssistChoice) -> LocalizedStringResource {
        switch choice {
        case .standard: assistStandardDetail
        case .wide: assistWideDetail
        case .waitForMe: assistWaitForMeDetail
        }
    }

    static func themeName(_ theme: Theme) -> LocalizedStringResource {
        switch theme {
        case .system: themeSystem
        case .light: themeLight
        case .dark: themeDark
        }
    }

    static func themeLook(_ theme: Theme) -> DSThemeLook {
        switch theme {
        case .system: .system
        case .light: .light
        case .dark: .dark
        }
    }
}
