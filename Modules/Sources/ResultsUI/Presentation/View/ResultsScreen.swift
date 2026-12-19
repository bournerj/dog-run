import DesignSystem
import RunComponent
import SwiftUI

struct ResultsScreen: View {
    @State var viewModel: any ResultsViewModel

    var body: some View {
        VStack(spacing: DSSpacing.none) {
            DSRunScene(.finished).ignoresSafeArea(edges: .top)
            if let state = viewModel.state {
                DSResultsPanel(
                    stars: state.stars,
                    headline: ResultsStrings.title,
                    time: state.time,
                    badge: badge(state.badge),
                    detail: detail(state.detail),
                    spoken: ResultsStrings.accessibility(DSTimeFormat.spoken(state.time), state.stars)
                ) {
                    if state.next != nil {
                        DSPrimaryButton(ResultsStrings.next, action: viewModel.next)
                    }
                    HStack(spacing: DSSpacing.s) {
                        DSSecondaryButton(ResultsStrings.retry, action: viewModel.retry)
                        DSSecondaryButton(ResultsStrings.courses, action: viewModel.courses)
                    }
                }
            } else {
                DSScreen { EmptyView() }
            }
        }
        .task { viewModel.load() }
    }

    private func badge(_ badge: ResultsState.Badge?) -> LocalizedStringResource? {
        switch badge {
        case .newBest(let improvement): ResultsStrings.newBest(DSTimeFormat.shortSpan(improvement))
        case .firstFinish: ResultsStrings.firstFinish
        case nil: nil
        }
    }

    private func detail(_ detail: ResultsState.Detail) -> LocalizedStringResource {
        switch detail {
        case .gold: ResultsStrings.goldDetail
        case .twoStars(let toBeat): ResultsStrings.starsDetail(2, DSTimeFormat.clock(toBeat))
        case .oneStar(let toBeat): ResultsStrings.starsDetailOne(DSTimeFormat.clock(toBeat))
        }
    }
}
