import Foundation

/// Every piece of user-visible text in ResultsUI, as a typed key into
/// `Resources/Localizable.xcstrings`. The English text lives only in that
/// catalog. Views refer to these constants and never write text themselves.
///
/// Key naming: `<module>.<screen or area>.<element>`, lower case, with
/// underscores between words.
enum ResultsStrings {
    /// Headline of the screen shown when the dog crosses the finish line.
    static let title = LocalizedStringResource(
        "results.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Headline of the screen shown when the dog crosses the finish line."
    )

    /// Badge when this run beat the player's best time. %@ is how much faster, for example 1.6s, with a short s and no space.
    static func newBest(_ time: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "results.new_best",
            defaultValue: "\(time)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Badge when this run beat the player's best time. %@ is how much faster, for example 1.6s, with a short s and no space."
        )
    }

    /// Badge when the player finished this course for the first time.
    static let firstFinish = LocalizedStringResource(
        "results.first_finish",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Badge when the player finished this course for the first time."
    )

    /// Line under the time. %1$lld is the stars earned, 1 or 2. %2$@ is the time to beat for 3 stars, for example 0:52.0.
    static func starsDetail(_ stars: Int, _ time: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "results.stars_detail",
            defaultValue: "\(stars) \(time)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Line under the time. %1$lld is the stars earned, 1 or 2. %2$@ is the time to beat for 3 stars, for example 0:52.0."
        )
    }

    /// Line under the time when 1 star was earned. %@ is the time to beat for 2 stars, for example 1:00.0.
    static func starsDetailOne(_ time: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "results.stars_detail_one",
            defaultValue: "\(time)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Line under the time when 1 star was earned. %@ is the time to beat for 2 stars, for example 1:00.0."
        )
    }

    /// Line under the time when all 3 stars were earned.
    static let goldDetail = LocalizedStringResource(
        "results.gold_detail",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Line under the time when all 3 stars were earned."
    )

    /// Main button on the results screen. Starts the next course.
    static let next = LocalizedStringResource(
        "results.next",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Main button on the results screen. Starts the next course."
    )

    /// Button on the results screen that runs the same course again.
    static let retry = LocalizedStringResource(
        "results.retry",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button on the results screen that runs the same course again."
    )

    /// Button on the results screen that goes back to the list of courses.
    static let courses = LocalizedStringResource(
        "results.courses",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button on the results screen that goes back to the list of courses."
    )

    /// Spoken by VoiceOver when the results screen opens. %1$@ is the finish time, for example 56.8 seconds. %2$lld is the stars earned.
    static func accessibility(_ time: String, _ stars: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "results.accessibility",
            defaultValue: "\(time) \(stars)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken by VoiceOver when the results screen opens. %1$@ is the finish time, for example 56.8 seconds. %2$lld is the stars earned."
        )
    }

    /// Line on the results screen saying how many bones the run paid. %lld is the number; bones are the in-game currency. The first form is for exactly 1.
    static func bonesEarned(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "results.bones",
            defaultValue: "\(count)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Line on the results screen saying how many bones the run paid. %lld is the number; bones are the in-game currency. The first form is for exactly 1."
        )
    }

    /// Line on the results screen when the run completed an achievement. %@ is the achievement's name, for example First finish.
    static func achievementUnlocked(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "results.achievement",
            defaultValue: "\(name)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Line on the results screen when the run completed an achievement. %@ is the achievement's name, for example First finish."
        )
    }
}
