import Foundation

/// Every piece of user-visible text in HomeUI, as a typed key into
/// `Resources/Localizable.xcstrings`. The English text lives only in that
/// catalog. Views refer to these constants and never write text themselves.
///
/// Key naming: `<module>.<screen or area>.<element>`, lower case, with
/// underscores between words.
enum HomeStrings {
    /// The game's name, large, at the top of the Home screen.
    static let title = LocalizedStringResource(
        "home.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The game's name, large, at the top of the Home screen."
    )

    /// Line under the game's name on Home. Biscuit is the dog's name.
    static let subtitle = LocalizedStringResource(
        "home.subtitle",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Line under the game's name on Home. Biscuit is the dog's name."
    )

    /// Main button on Home. Opens the list of courses.
    static let play = LocalizedStringResource(
        "home.play",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Main button on Home. Opens the list of courses."
    )

    /// Title of the screen that lists the courses.
    static let coursesTitle = LocalizedStringResource(
        "courses.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the screen that lists the courses."
    )

    /// Under a course name when the player has not finished it.
    static let courseNotFinished = LocalizedStringResource(
        "courses.detail.not_finished",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under a course name when the player has not finished it."
    )

    /// Under a course name once finished. %1$@ is the best time, for example 0:42.1. %2$lld is the stars earned, 1 to 3.
    static func courseBest(_ time: String, _ stars: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "courses.detail.best",
            defaultValue: "\(time) \(stars)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a course name once finished. %1$@ is the best time, for example 0:42.1. %2$lld is the stars earned, 1 to 3."
        )
    }

    /// Under the name of a course that is not open yet. %lld is the total number of stars the player needs.
    static func courseLocked(_ stars: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "courses.detail.locked",
            defaultValue: "\(stars)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the name of a course that is not open yet. %lld is the total number of stars the player needs."
        )
    }

    /// Main button at the bottom of the course list. %@ is the name of the chosen course, for example Puddle Park.
    static func startCourse(_ course: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "courses.start",
            defaultValue: "\(course)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Main button at the bottom of the course list. %@ is the name of the chosen course, for example Puddle Park."
        )
    }

    /// Secondary button on Home that opens Settings.
    static let settingsButton = LocalizedStringResource(
        "home.settings",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Secondary button on Home that opens Settings."
    )

    /// Spoken by VoiceOver as the value of the course that is chosen.
    static let courseSelected = LocalizedStringResource(
        "courses.state.selected",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken by VoiceOver as the value of the course that is chosen."
    )

    /// VoiceOver label for the round trophy button at the top right of Home. The button shows only an icon.
    static let achievementsButton = LocalizedStringResource(
        "home.achievements",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "VoiceOver label for the round trophy button at the top right of Home. The button shows only an icon."
    )

    /// Secondary button on Home that opens the shop.
    static let shopButton = LocalizedStringResource(
        "home.shop",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Secondary button on Home that opens the shop."
    )
}
