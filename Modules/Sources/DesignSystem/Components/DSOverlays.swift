import SwiftUI

/// The huge word in the middle of the Run screen: 3, 2, 1, GO!, with a hint
/// under it.
public struct DSCountdown: View {
    private let text: LocalizedStringResource?
    private let number: Int?
    private let hint: LocalizedStringResource?
    private let spoken: LocalizedStringResource

    public init(number: Int, spoken: LocalizedStringResource) {
        self.text = nil
        self.number = number
        self.hint = nil
        self.spoken = spoken
    }

    public init(text: LocalizedStringResource, hint: LocalizedStringResource) {
        self.text = text
        self.number = nil
        self.hint = hint
        self.spoken = hint
    }

    /// The number, or the word, as it is read out and shown.
    private var label: Text {
        if let number { Text(number, format: .number) } else { Text(text ?? spoken) }
    }

    public var body: some View {
        VStack(spacing: DSSpacing.m) {
            label
            .dsTextStyle(.hero, color: DSColor.onAccent)
            .shadow(color: DSColor.dimming, radius: DSSpacing.xs)
            if let hint {
                Text(hint)
                    .dsTextStyle(.bodyEmphasis, color: DSColor.onBoost)
                    .padding(.horizontal, DSSpacing.l)
                    .padding(.vertical, DSSpacing.s)
                    .background(DSColor.boost, in: Capsule())
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityHint(Text(spoken))
    }
}

/// A short word that pops up after a tap: Boost!, Dodged!, Bonk!.
public struct DSOutcomeBadge: View {
    public enum Tone {
        case collected
        case dodged
        case hit
    }

    private let text: LocalizedStringResource
    private let tone: Tone

    public init(_ text: LocalizedStringResource, tone: Tone) {
        self.text = text
        self.tone = tone
    }

    public var body: some View {
        Text(text)
            .dsTextStyle(.heading, color: tone == .hit ? DSColor.onSlow : DSColor.onBoost)
            .padding(.horizontal, DSSpacing.l)
            .padding(.vertical, DSSpacing.xs)
            .background(tone == .hit ? DSColor.slow : DSColor.boost, in: Capsule())
    }
}

/// A card over a dimmed screen, for the pause menu. Holds a title, a line of
/// detail and the buttons.
public struct DSModalCard<Buttons: View>: View {
    private let title: LocalizedStringResource
    private let detail: LocalizedStringResource
    private let buttons: Buttons

    public init(title: LocalizedStringResource, detail: LocalizedStringResource, @ViewBuilder buttons: () -> Buttons) {
        self.title = title
        self.detail = detail
        self.buttons = buttons()
    }

    public var body: some View {
        ZStack {
            DSColor.dimming.ignoresSafeArea()
            VStack(alignment: .leading, spacing: DSSpacing.m) {
                VStack(alignment: .leading, spacing: DSSpacing.xs) {
                    Text(title).dsTextStyle(.heading).accessibilityAddTraits(.isHeader)
                    Text(detail).dsTextStyle(.footnote)
                }
                buttons
            }
            .padding(DSSpacing.l)
            .frame(maxWidth: DSSize.cardMaxWidth, alignment: .leading)
            .background(DSColor.card, in: RoundedRectangle(cornerRadius: DSRadius.card))
            .padding(DSSpacing.l)
        }
        .accessibilityAddTraits(.isModal)
    }
}

/// A small gold or blue badge, like "New best · 1.6s faster".
public struct DSBadge: View {
    private let text: LocalizedStringResource

    public init(_ text: LocalizedStringResource) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .dsTextStyle(.footnote, color: DSColor.onBoost)
            .fontWeight(.bold)
            .padding(.horizontal, DSSpacing.s)
            .padding(.vertical, DSSpacing.xxs)
            .background(DSColor.boost, in: Capsule())
    }
}
