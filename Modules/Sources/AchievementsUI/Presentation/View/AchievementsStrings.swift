import Foundation

/// Every piece of user-visible text in AchievementsUI, as a typed key into
/// `Resources/Localizable.xcstrings`. The English text lives only in that
/// catalog. Views refer to these constants and never write text themselves.
///
/// Key naming: `<module>.<screen or area>.<element>`, lower case, with
/// underscores between words.
enum AchievementsStrings {
    /// Title of the Achievements screen.
    static let title = LocalizedStringResource(
        "achievements.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Achievements screen."
    )

    /// Status on a finished achievement card. %lld is the bones it paid.
    static func done(_ bones: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "achievements.done",
            defaultValue: "\(bones)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Status on a finished achievement card. %lld is the bones it paid."
        )
    }

    /// Status on an unfinished achievement card. %1$lld is how many so far, %2$lld how many are needed.
    static func progress(_ done: Int, _ goal: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "achievements.progress",
            defaultValue: "\(done) \(goal)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Status on an unfinished achievement card. %1$lld is how many so far, %2$lld how many are needed."
        )
    }
}
