import Foundation

/// Times as the design shows them. A time is a `Duration`; this turns it into
/// text for the screen and for VoiceOver.
public enum DSTimeFormat {
    /// The run clock and best times: 0:12.4, 1:05.0. Tenths are cut, not rounded,
    /// so the clock never shows a time the dog has not reached.
    public static func clock(_ duration: Duration) -> String {
        let tenths = max(0, Int((duration / .milliseconds(100)).rounded(.down)))
        let minutes = tenths / 600
        let seconds = (tenths % 600) / 10
        return "\(minutes):" + (seconds < 10 ? "0" : "") + "\(seconds).\(tenths % 10)"
    }

    /// A short span: 1.6s, with the unit right after the number.
    public static func shortSpan(_ duration: Duration) -> String {
        let tenths = max(0, Int((duration / .milliseconds(100)).rounded()))
        return "\(tenths / 10).\(tenths % 10)s"
    }

    /// The same time spoken: "12.4 seconds", "1 minute, 5 seconds".
    public static func spoken(_ duration: Duration) -> String {
        duration.formatted(.units(allowed: [.minutes, .seconds], width: .wide, fractionalPart: .show(length: 1)))
    }
}
