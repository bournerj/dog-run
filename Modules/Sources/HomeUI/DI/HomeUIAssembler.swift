import ProgressComponent
import RunComponent
import SwiftUI

/// Builds Home and the course list. Where "Play" and "Start" lead is decided
/// by the caller (the app's navigation).
public struct HomeUIAssembler {
    private let getLevels: any GetLevels
    private let getProgress: any GetProgress

    public init(getLevels: any GetLevels, getProgress: any GetProgress) {
        self.getLevels = getLevels
        self.getProgress = getProgress
    }

    public func makeHomeScreen(
        onPlay: @escaping () -> Void,
        onShop: @escaping () -> Void,
        onSettings: @escaping () -> Void,
        onAchievements: @escaping () -> Void
    ) -> some View {
        HomeScreen(onPlay: onPlay, onShop: onShop, onSettings: onSettings, onAchievements: onAchievements)
    }

    /// `preselected` is the course to have chosen when the list opens.
    public func makeCoursesScreen(preselected: Int? = nil, onStart: @escaping (Level) -> Void) -> some View {
        CoursesScreen(viewModel: RealCoursesViewModel(
            getLevels: getLevels,
            getProgress: getProgress,
            preselected: preselected,
            onStart: onStart
        ))
    }
}
