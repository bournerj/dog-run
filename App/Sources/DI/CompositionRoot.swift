import Cache
import Foundation
import HomeUI
import ProgressComponent
import ResultsUI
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
        recordRunResult: progressComponentAssembler.recordRunResult
    )

    // MARK: Settings

    /// How forgiving the tap timing is. Until Settings has a choice, VoiceOver
    /// and Switch Control players get "Wait for me", as the design says.
    var timingAssist: TimingAssist {
        UIAccessibility.isVoiceOverRunning || UIAccessibility.isSwitchControlRunning ? .waitForMe : .standard
    }

    private static func cacheDirectory() -> URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return support.appending(path: "DogRun", directoryHint: .isDirectory)
    }
}
