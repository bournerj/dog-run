import SwiftUI

/// The hint pill at the bottom of the Run screen: gold for what speeds the dog
/// up, blue for what slows it down. Each has an arrow too, so colour is never
/// the only sign.
public struct DSPromptPill: View {
    public enum Kind {
        case boost
        case slow
    }

    private let kind: Kind
    private let text: LocalizedStringResource
    private let spoken: LocalizedStringResource?

    /// `spoken` replaces the label for VoiceOver when the text is not good to hear.
    public init(_ kind: Kind, text: LocalizedStringResource, spoken: LocalizedStringResource? = nil) {
        self.kind = kind
        self.text = text
        self.spoken = spoken
    }

    private var fill: Color { kind == .boost ? DSColor.boost : DSColor.slow }
    private var ink: Color { kind == .boost ? DSColor.onBoost : DSColor.onSlow }

    public var body: some View {
        HStack(spacing: DSSpacing.xs) {
            Image(systemName: (kind == .boost ? DSIcon.boostArrow : DSIcon.slowArrow).rawValue)
                .accessibilityHidden(true)
            Text(text)
        }
        .dsTextStyle(.bodyEmphasis, color: ink)
        .padding(.horizontal, DSSpacing.l)
        .padding(.vertical, DSSpacing.s)
        .background(fill, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(spoken ?? text))
        .accessibilityValue(Text(kind == .boost ? DSStrings.boostMark : DSStrings.slowMark))
    }
}
