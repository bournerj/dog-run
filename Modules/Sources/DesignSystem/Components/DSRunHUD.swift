import SwiftUI

/// The bar across the top of the Run screen: pause, the speed meter and the
/// clock, with how far along the course the dog is under it.
public struct DSRunHUD: View {
    private let speed: Double
    private let time: Duration
    private let progress: Double
    private let onPause: () -> Void

    /// `speed` is the multiple of normal speed: 1.0 is 100%.
    public init(speed: Double, time: Duration, progress: Double, onPause: @escaping () -> Void) {
        self.speed = speed
        self.time = time
        self.progress = progress
        self.onPause = onPause
    }

    private var percent: Int { Int((speed * 100).rounded()) }
    private var isBoosted: Bool { speed > 1.02 }
    private var isSlowed: Bool { speed < 0.98 }

    public var body: some View {
        VStack(spacing: DSSpacing.xs) {
            HStack(spacing: DSSpacing.m) {
                DSIconButton(.pause, label: DSStrings.pause, action: onPause)
                VStack(spacing: DSSpacing.xxs) {
                    HStack {
                        Text(DSStrings.speedLabel).dsTextStyle(.caption).tracking(0.5)
                        Spacer()
                        Text(Double(percent) / 100, format: .percent.precision(.fractionLength(0))).dsTextStyle(.footnote, color: DSColor.label).monospacedDigit()
                    }
                    DSMeter(
                        value: min(1, speed / 2),
                        fill: isSlowed ? DSColor.slow : DSColor.boost,
                        track: DSColor.fill,
                        height: DSSize.progress
                    )
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(DSStrings.speedAccessibility(percent)))
                Text(DSTimeFormat.clock(time))
                    .dsTextStyle(.subtitle)
                    .monospacedDigit()
                    .accessibilityLabel(Text(DSStrings.timeAccessibility(DSTimeFormat.spoken(time))))
            }
            .padding(DSSpacing.s)
            .background(DSColor.card, in: RoundedRectangle(cornerRadius: DSRadius.card))
            HStack(spacing: DSSpacing.s) {
                DSMeter(value: progress, fill: DSColor.accent, track: DSColor.fill, height: DSSize.courseProgress)
                Text(progress, format: .percent.precision(.fractionLength(0)))
                    .dsTextStyle(.caption, color: DSColor.label)
                    .monospacedDigit()
            }
            .padding(.horizontal, DSSpacing.xs)
            .padding(.vertical, DSSpacing.xxs)
            .background(DSColor.card.opacity(0.85), in: Capsule())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(DSStrings.courseProgress(Int(progress * 100))))
        }
        .padding(.horizontal, DSSpacing.m)
    }
}

/// A rounded bar that fills from the left.
struct DSMeter: View {
    let value: Double
    let fill: Color
    let track: Color
    let height: CGFloat

    var body: some View {
        Capsule()
            .fill(track)
            .frame(height: height)
            .overlay(alignment: .leading) {
                GeometryReader { geometry in
                    Capsule()
                        .fill(fill)
                        .frame(width: geometry.size.width * min(1, max(0, value)))
                }
            }
    }
}
