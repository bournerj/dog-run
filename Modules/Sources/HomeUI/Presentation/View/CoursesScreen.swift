import DesignSystem
import ProgressComponent
import RunComponent
import SwiftUI

struct CoursesScreen: View {
    @State var viewModel: any CoursesViewModel

    var body: some View {
        let state = viewModel.state
        DSScreen {
            VStack(spacing: DSSpacing.none) {
                ScrollView {
                    VStack(spacing: DSSpacing.s) {
                        ForEach(state.rows) { row in
                            DSCourseRow(
                                number: row.level.number,
                                name: DSCourseName.name(for: row.level.number),
                                detail: detail(row),
                                state: row.isLocked ? .locked : .open(stars: row.progress?.stars ?? 0),
                                isSelected: state.selected == row.level.number,
                                selectedLabel: HomeStrings.courseSelected
                            ) {
                                viewModel.select(row.level.number)
                            }
                        }
                    }
                    .padding(DSSpacing.m)
                }
                if let level = state.selectedLevel {
                    DSBottomPanel {
                        DSPrimaryButton(HomeStrings.startCourse(String(localized: DSCourseName.name(for: level.number))), action: viewModel.start)
                    }
                }
            }
        }
        .navigationTitle(Text(HomeStrings.coursesTitle))
        .onAppear { viewModel.load() }
    }

    private func detail(_ row: CoursesState.Row) -> LocalizedStringResource {
        if row.isLocked { return HomeStrings.courseLocked(row.level.starsToUnlock) }
        guard let progress = row.progress else { return HomeStrings.courseNotFinished }
        return HomeStrings.courseBest(DSTimeFormat.clock(progress.bestTime), progress.stars)
    }
}
