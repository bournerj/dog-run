import DesignSystem
import Foundation
import Testing

struct DSTimeFormatTests {
    private let english = Locale(identifier: "en_GB")
    private let german = Locale(identifier: "de_DE")

    @Test func clockShowsMinutesSecondsAndTenths() {
        #expect(DSTimeFormat.clock(.milliseconds(12_400), locale: english) == "0:12.4")
        #expect(DSTimeFormat.clock(.seconds(65), locale: english) == "1:05.0")
    }

    @Test func clockCutsTenthsRatherThanRounding() {
        #expect(DSTimeFormat.clock(.milliseconds(12_499), locale: english) == "0:12.4")
        #expect(DSTimeFormat.clock(.milliseconds(59_999), locale: english) == "0:59.9")
    }

    @Test func clockUsesTheRegionsDecimalSeparator() {
        #expect(DSTimeFormat.clock(.milliseconds(12_400), locale: german) == "0:12,4")
    }

    @Test func shortSpanFollowsTheRegion() {
        #expect(DSTimeFormat.shortSpan(.milliseconds(1_600), locale: english) == "1.6s")
        #expect(DSTimeFormat.shortSpan(.milliseconds(1_600), locale: german).hasPrefix("1,6"))
    }
}
