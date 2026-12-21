import Foundation

/// Times as the design shows them. A time is a `Duration`; this turns it into
/// text for the screen and for VoiceOver.
public enum DSTimeFormat {
    /// The run clock and best times: 0:12.4, 1:05.0, with the region's own
    /// separators. Tenths are cut, not rounded, so the clock never shows a time
    /// the dog has not reached.
    public static func clock(_ duration: Duration, locale: Locale = .autoupdatingCurrent) -> String {
        max(.zero, duration).formatted(
            .time(pattern: .minuteSecond(padMinuteToLength: 1, fractionalSecondsLength: 1, roundFractionalSeconds: .down))
                .locale(locale)
        )
    }

    /// A short span: 1.6s, written as the region writes seconds.
    public static func shortSpan(_ duration: Duration, locale: Locale = .autoupdatingCurrent) -> String {
        max(.zero, duration).formatted(
            .units(allowed: [.seconds], width: .narrow, fractionalPart: .show(length: 1))
                .locale(locale)
        )
    }

    /// The same time spoken: "12.4 seconds", "1 minute, 5 seconds".
    public static func spoken(_ duration: Duration) -> String {
        duration.formatted(.units(allowed: [.minutes, .seconds], width: .wide, fractionalPart: .show(length: 1)))
    }
}
