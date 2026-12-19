import AchievementsUI
import Cache
import Foundation
import HomeUI
import ProgressComponent
import ResultsUI
import RewardsComponent
import SettingsComponent
import SettingsUI
import ShopUI
import RunComponent
import RunUI
import UIKit

/// The one place where every module gets wired together.
///
/// Library and component assemblers are created first, then handed to the UI
/// assemblers that need them. No module creates its own dependencies, which
/// keeps each one testable on its own.
final class CompositionRoot {
    // MARK: Libraries

    private let cacheProvider = FileCacheProvider(directory: CompositionRoot.cacheDirectory())

    // MARK: Components

    private let runComponentAssembler = RunComponentAssembler()
    private lazy var progressComponentAssembler = ProgressComponentAssembler(cacheProvider: cacheProvider)
    private lazy var settingsComponentAssembler = SettingsComponentAssembler(cacheProvider: cacheProvider)
    private lazy var rewardsComponentAssembler = RewardsComponentAssembler(cacheProvider: cacheProvider)

    // MARK: UI

    lazy var homeUIAssembler = HomeUIAssembler(
        getLevels: runComponentAssembler.getLevels,
        getProgress: progressComponentAssembler.getProgress
    )

    lazy var runUIAssembler = RunUIAssembler(
        startRun: runComponentAssembler.startRun,
        advanceRun: runComponentAssembler.advanceRun,
        tapInRun: runComponentAssembler.tapInRun,
        duckInRun: runComponentAssembler.duckInRun,
        showTipOnce: progressComponentAssembler.showTipOnce
    )

    lazy var resultsUIAssembler = ResultsUIAssembler(
        getLevels: runComponentAssembler.getLevels,
        getProgress: progressComponentAssembler.getProgress,
        recordRunResult: progressComponentAssembler.recordRunResult,
        recordRunRewards: rewardsComponentAssembler.recordRunRewards
    )

    lazy var settingsUIAssembler = SettingsUIAssembler(
        getSettings: settingsComponentAssembler.getSettings,
        saveSettings: settingsComponentAssembler.saveSettings
    )

    lazy var achievementsUIAssembler = AchievementsUIAssembler(
        getAchievements: rewardsComponentAssembler.getAchievements
    )

    lazy var shopUIAssembler = ShopUIAssembler(
        getShop: rewardsComponentAssembler.getShop,
        buyItem: rewardsComponentAssembler.buyItem,
        equipItem: rewardsComponentAssembler.equipItem
    )

    // MARK: Rewards

    /// What Biscuit is wearing now.
    func outfit() -> Outfit {
        rewardsComponentAssembler.getShop().outfit
    }

    // MARK: Settings

    func settings() -> Settings {
        settingsComponentAssembler.getSettings()
    }


    /// How forgiving the timing is. Until the player has chosen, VoiceOver and
    /// Switch Control players get "Wait for me", as the design says.
    func timingAssist(for settings: Settings) -> TimingAssist {
        if !settings.isTimingAssistChosen,
           UIAccessibility.isVoiceOverRunning || UIAccessibility.isSwitchControlRunning {
            return .waitForMe
        }
        switch settings.timingAssist {
        case .standard: return .standard
        case .wide: return .wide
        case .waitForMe: return .waitForMe
        }
    }

    private static func cacheDirectory() -> URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return support.appending(path: "DogRun", directoryHint: .isDirectory)
    }
}
