import SwiftUI

/// The white panel under the finish scene: stars, headline, the time, a badge
/// and a line of detail. Buttons go in `buttons`.
public struct DSResultsPanel<Buttons: View>: View {
    private let stars: Int
    private let headline: LocalizedStringResource
    private let time: Duration
    private let badge: LocalizedStringResource?
    private let detail: LocalizedStringResource
    private let rewards: [LocalizedStringResource]
    private let spoken: LocalizedStringResource
    private let buttons: Buttons

    public init(
        stars: Int,
        headline: LocalizedStringResource,
        time: Duration,
        badge: LocalizedStringResource?,
        detail: LocalizedStringResource,
        rewards: [LocalizedStringResource] = [],
        spoken: LocalizedStringResource,
        @ViewBuilder buttons: () -> Buttons
    ) {
        self.stars = stars
        self.headline = headline
        self.time = time
        self.badge = badge
        self.detail = detail
        self.rewards = rewards
        self.spoken = spoken
        self.buttons = buttons()
    }

    public var body: some View {
        VStack(spacing: DSSpacing.m) {
            VStack(spacing: DSSpacing.xs) {
                DSStars(earned: stars, size: .result)
                Text(headline).dsTextStyle(.heading).accessibilityAddTraits(.isHeader)
                Text(DSTimeFormat.clock(time)).dsTextStyle(.score).monospacedDigit()
                if let badge { DSBadge(badge) }
                Text(detail).dsTextStyle(.footnote)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(spoken))
            .accessibilityAddTraits(.isHeader)
            if !rewards.isEmpty {
                VStack(spacing: DSSpacing.xxs) {
                    ForEach(Array(rewards.enumerated()), id: \.offset) { _, line in
                        Text(line).dsTextStyle(.bodyEmphasis)
                    }
                }
                .multilineTextAlignment(.center)
            }
            Spacer(minLength: DSSpacing.m)
            VStack(spacing: DSSpacing.s) { buttons }
                .frame(maxWidth: DSSize.cardMaxWidth)
        }
        .padding(DSSpacing.l)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DSColor.background)
    }
}
