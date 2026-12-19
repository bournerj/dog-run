import ProgressComponent
import RunComponent
import SwiftUI

/// Builds the Results screen. Where its buttons lead is decided by the caller
/// (the app's navigation).
public struct ResultsUIAssembler {
    private let getLevels: any GetLevels
    private let getProgress: any GetProgress
    private let recordRunResult: any RecordRunResult

    public init(getLevels: any GetLevels, getProgress: any GetProgress, recordRunResult: any RecordRunResult) {
        self.getLevels = getLevels
        self.getProgress = getProgress
        self.recordRunResult = recordRunResult
    }

    /// `time` is the finish time of the run. The screen saves it as a result.
    public func makeResultsScreen(
        level: Level,
        time: Duration,
        onNext: @escaping (Level) -> Void,
        onRetry: @escaping () -> Void,
        onCourses: @escaping () -> Void
    ) -> some View {
        ResultsScreen(viewModel: RealResultsViewModel(
            level: level,
            time: time,
            getLevels: getLevels,
            getProgress: getProgress,
            recordRunResult: recordRunResult,
            onNext: onNext,
            onRetry: onRetry,
            onCourses: onCourses
        ))
    }
}
