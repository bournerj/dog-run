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

    public var body: some View {
        VStack(spacing: DSSpacing.m) {
            Group {
                if let number { Text(number, format: .number) } else if let text { Text(text) }
            }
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
        .accessibilityLabel(Text(number.map { "\($0)" } ?? ""))
        .accessibilityHint(Text(spoken))
    }
}

/// A short word that pops up after a tap: Perfect!, Good, Missed.
public struct DSOutcomeBadge: View {
    public enum Tone {
        case perfect
        case good
        case miss
    }

    private let text: LocalizedStringResource
    private let tone: Tone

    public init(_ text: LocalizedStringResource, tone: Tone) {
        self.text = text
        self.tone = tone
    }

    public var body: some View {
        Text(text)
            .dsTextStyle(.heading, color: tone == .miss ? DSColor.onSlow : DSColor.onBoost)
            .padding(.horizontal, DSSpacing.l)
            .padding(.vertical, DSSpacing.xs)
            .background(tone == .miss ? DSColor.slow : DSColor.boost, in: Capsule())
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

/// The ring that closes around the next obstacle. It closes in on `target`;
/// a tap while it is near the target is Perfect.
public struct DSTimingRing: View {
    private let progress: Double
    private let isSlowDown: Bool
    @ScaledMetric(relativeTo: .body) private var size = DSSize.ring

    /// `progress` runs from 0 (just appeared) to 1 (the dog is there).
    public init(progress: Double, isSlowDown: Bool) {
        self.progress = progress
        self.isSlowDown = isSlowDown
    }

    public var body: some View {
        let tint = isSlowDown ? DSColor.slow : DSColor.boost
        ZStack {
            Circle().strokeBorder(DSColor.onAccent, lineWidth: DSSize.ringStroke)
            Circle()
                .strokeBorder(tint, style: StrokeStyle(lineWidth: DSSize.ringStroke, dash: [DSSpacing.s, DSSpacing.xs]))
                .scaleEffect(0.62)
            Circle()
                .strokeBorder(DSColor.onAccent.opacity(0.9), lineWidth: DSSize.ringStroke)
                .scaleEffect(1.6 - 0.98 * progress)
                .opacity(progress < 0.02 ? 0 : 1)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
