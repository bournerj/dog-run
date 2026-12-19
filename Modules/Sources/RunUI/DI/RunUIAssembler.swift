import RunComponent
import SwiftUI

/// Builds the Run screen. What happens when the dog finishes, or the player
/// quits, is decided by the caller (the app's navigation).
public struct RunUIAssembler {
    private let startRun: any StartRun
    private let advanceRun: any AdvanceRun
    private let tapInRun: any TapInRun
    private let duckInRun: any DuckInRun

    public init(startRun: any StartRun, advanceRun: any AdvanceRun, tapInRun: any TapInRun, duckInRun: any DuckInRun) {
        self.startRun = startRun
        self.advanceRun = advanceRun
        self.tapInRun = tapInRun
        self.duckInRun = duckInRun
    }

    public func makeRunScreen(
        level: Level,
        assist: TimingAssist,
        onFinished: @escaping (RunState) -> Void,
        onQuit: @escaping () -> Void
    ) -> some View {
        RunScreen(viewModel: RealRunViewModel(
            level: level,
            assist: assist,
            startRun: startRun,
            advanceRun: advanceRun,
            tapInRun: tapInRun,
            duckInRun: duckInRun,
            onFinished: onFinished,
            onQuit: onQuit
        ))
    }
}
