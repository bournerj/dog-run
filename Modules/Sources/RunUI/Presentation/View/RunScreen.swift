import DesignSystem
import RunComponent
import SwiftUI

struct RunScreen: View {
    let hapticsEnabled: Bool
    @State var viewModel: any RunViewModel
    @State private var isTouching = false

    var body: some View {
        let state = viewModel.state
        ZStack {
            DSRunScene(state.scene).ignoresSafeArea()
            tapLayer
            VStack(spacing: DSSpacing.m) {
                DSRunHUD(
                    speed: state.run.speed,
                    time: state.run.elapsed,
                    progress: state.run.progress,
                    onPause: viewModel.pause
                )
                accessibleTapTarget
                Spacer()
                Spacer()
                Spacer()
                Spacer()
                promptView(state)
                    .padding(.bottom, DSSpacing.l)
            }
            .allowsHitTesting(!state.isPaused && !state.showsTutorial)
            overlay(state)
            if state.isPaused { pauseCard(state) }
            if state.showsTutorial { tutorialCard }
        }
        .task { await frameLoop() }
        .sensoryFeedback(trigger: state.outcome?.sequence) { _, _ in
            guard hapticsEnabled else { return nil }
            return switch state.outcome?.result {
            case .collected: .success
            case .dodged: .impact
            case .hit: .warning
            case nil: nil
            }
        }
        .onChange(of: state.outcome) { _, outcome in
            if let outcome { announce(RunStrings.outcome(outcome.result)) }
        }
        .onChange(of: state.prompt) { _, prompt in
            if let prompt { announce(spoken(prompt)) }
        }
        .onChange(of: state.run.countdownNumber) { _, number in
            if let number { AccessibilityNotification.Announcement("\(number)").post() }
        }
    }

    // MARK: Pieces

    /// For everyone who can see: the whole screen is one big touch target.
    /// A quick touch jumps; holding ducks.
    private var tapLayer: some View {
        Rectangle()
            .fill(.clear)
            .contentShape(Rectangle())
            .ignoresSafeArea()
            .gesture(
                DragGesture(minimumDistance: DSSpacing.none)
                    .onChanged { _ in
                        if !isTouching {
                            isTouching = true
                            viewModel.touchDown()
                        }
                    }
                    .onEnded { _ in
                        isTouching = false
                        viewModel.touchUp()
                    }
            )
            .accessibilityHidden(true)
    }

    /// For VoiceOver and Switch Control: the same tap as one button, under the
    /// top bar so it doesn't cover the pause button.
    private var accessibleTapTarget: some View {
        Rectangle()
            .fill(.clear)
            .allowsHitTesting(false)
            .accessibilityElement()
            .accessibilityLabel(Text(RunStrings.playArea))
            .accessibilityHint(Text(RunStrings.playAreaHint))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { viewModel.tap() }
    }

    @ViewBuilder
    private func overlay(_ state: RunScreenState) -> some View {
        if let number = state.run.countdownNumber {
            DSCountdown(number: number, spoken: RunStrings.countdownHint).allowsHitTesting(false)
        } else if state.run.isLaunchWindowOpen {
            DSCountdown(text: RunStrings.go, hint: RunStrings.launchHint).allowsHitTesting(false)
        } else if let outcome = state.outcome {
            VStack {
                Spacer()
                DSOutcomeBadge(RunStrings.outcome(outcome.result), tone: tone(outcome.result))
                    .transition(.scale.combined(with: .opacity))
                Spacer()
                Spacer()
                Spacer()
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private func promptView(_ state: RunScreenState) -> some View {
        switch state.prompt {
        case .ahead(let kind, let isElevated):
            DSPromptPill(kind.isSlowDown ? .slow : .boost, text: RunStrings.prompt(for: kind, isElevated: isElevated))
        case .riding(let seconds):
            DSPromptPill(.boost, text: RunStrings.riding(seconds), spoken: RunStrings.ridingAccessibility(seconds))
        case .waiting(let move):
            DSPromptPill(.boost, text: RunStrings.waiting(move))
        case nil:
            EmptyView()
        }
    }

    private var tutorialCard: some View {
        DSStepsCard(
            title: RunStrings.tutorialTitle,
            steps: [RunStrings.tutorialStep1, RunStrings.tutorialStep2, RunStrings.tutorialStep3],
            buttonTitle: RunStrings.tutorialDone,
            action: viewModel.dismissTutorial
        )
    }

    private func pauseCard(_ state: RunScreenState) -> some View {
        DSModalCard(
            title: RunStrings.pauseTitle,
            detail: RunStrings.pauseDetail(
                String(localized: DSCourseName.name(for: state.courseNumber)),
                DSTimeFormat.clock(state.run.elapsed),
                Int(state.run.progress * 100)
            )
        ) {
            DSPrimaryButton(RunStrings.resume, action: viewModel.resume)
            DSSecondaryButton(RunStrings.restart, action: viewModel.restart)
            DSSecondaryButton(RunStrings.quit, action: viewModel.quit)
        }
    }

    // MARK: Helpers

    private func tone(_ result: EncounterResult) -> DSOutcomeBadge.Tone {
        switch result {
        case .collected: .collected
        case .dodged: .dodged
        case .hit: .hit
        }
    }

    private func spoken(_ prompt: RunScreenState.Prompt) -> LocalizedStringResource {
        switch prompt {
        case .ahead(let kind, let isElevated): RunStrings.prompt(for: kind, isElevated: isElevated)
        case .riding(let seconds): RunStrings.ridingAccessibility(seconds)
        case .waiting(let move): RunStrings.waiting(move)
        }
    }

    private func announce(_ text: LocalizedStringResource) {
        AccessibilityNotification.Announcement(String(localized: text)).post()
    }

    /// Drives the run at the screen's pace, until the screen goes away.
    private func frameLoop() async {
        let clock = ContinuousClock()
        var last = clock.now
        while !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(8))
            let now = clock.now
            let seconds = (now - last) / .seconds(1)
            last = now
            viewModel.advance(by: seconds)
        }
    }
}
