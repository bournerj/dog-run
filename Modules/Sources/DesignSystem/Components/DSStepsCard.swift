import SwiftUI

/// A card over a dimmed screen with a title, numbered steps and one button.
/// Used for the first-run "How to play".
public struct DSStepsCard: View {
    private let title: LocalizedStringResource
    private let steps: [LocalizedStringResource]
    private let buttonTitle: LocalizedStringResource
    private let action: () -> Void

    public init(
        title: LocalizedStringResource,
        steps: [LocalizedStringResource],
        buttonTitle: LocalizedStringResource,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.steps = steps
        self.buttonTitle = buttonTitle
        self.action = action
    }

    public var body: some View {
        ZStack {
            DSColor.dimming.ignoresSafeArea()
            VStack(alignment: .leading, spacing: DSSpacing.m) {
                Text(title).dsTextStyle(.heading).accessibilityAddTraits(.isHeader)
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: DSSpacing.s) {
                        let isGold = index.isMultiple(of: 2)
                        Text(index + 1, format: .number)
                            .dsTextStyle(.subheadlineEmphasis, color: isGold ? DSColor.onBoost : DSColor.onSlow)
                            .frame(width: DSSize.stepBadge, height: DSSize.stepBadge)
                            .background(isGold ? DSColor.boost : DSColor.slow, in: Circle())
                            .accessibilityHidden(true)
                        Text(step).dsTextStyle(.body)
                    }
                    .accessibilityElement(children: .combine)
                }
                DSPrimaryButton(buttonTitle, action: action)
            }
            .padding(DSSpacing.l)
            .frame(maxWidth: DSSize.cardMaxWidth, alignment: .leading)
            .background(DSColor.card, in: RoundedRectangle(cornerRadius: DSRadius.card))
            .padding(DSSpacing.l)
        }
        .accessibilityAddTraits(.isModal)
    }
}
