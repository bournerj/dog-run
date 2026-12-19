import ProgressComponent
import RunComponent
import SwiftUI

/// Builds the Run screen. What happens when the dog finishes, or the player
/// quits, is decided by the caller (the app's navigation).
public struct RunUIAssembler {
    private let startRun: any StartRun
    private let advanceRun: any AdvanceRun
    private let tapInRun: any TapInRun
    private let duckInRun: any DuckInRun
    private let showTipOnce: any ShowTipOnce

    public init(
        startRun: any StartRun,
        advanceRun: any AdvanceRun,
        tapInRun: any TapInRun,
        duckInRun: any DuckInRun,
        showTipOnce: any ShowTipOnce
    ) {
        self.startRun = startRun
        self.advanceRun = advanceRun
        self.tapInRun = tapInRun
        self.duckInRun = duckInRun
        self.showTipOnce = showTipOnce
    }

    public func makeRunScreen(
        level: Level,
        assist: TimingAssist,
        autoHop: Bool = false,
        hapticsEnabled: Bool = true,
        onFinished: @escaping (RunState) -> Void,
        onQuit: @escaping () -> Void
    ) -> some View {
        RunScreen(hapticsEnabled: hapticsEnabled, viewModel: RealRunViewModel(
            level: level,
            assist: assist,
            autoHop: autoHop,
            startRun: startRun,
            advanceRun: advanceRun,
            tapInRun: tapInRun,
            duckInRun: duckInRun,
            showTipOnce: showTipOnce,
            onFinished: onFinished,
            onQuit: onQuit
        ))
    }
}
