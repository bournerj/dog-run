import Foundation

/// Every piece of user-visible text in DesignSystem, as a typed key into
/// `Resources/Localizable.xcstrings`. The English text lives only in that
/// catalog. Views refer to these constants and never write text themselves.
///
/// Key naming: `<module>.<screen or area>.<element>`, lower case, with
/// underscores between words.
enum DSStrings {
    /// VoiceOver label for the round pause button on the Run screen. The button shows only an icon.
    static let pause = LocalizedStringResource(
        "ds.action.pause",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "VoiceOver label for the round pause button on the Run screen. The button shows only an icon."
    )

    /// Spoken by VoiceOver for the spinner inside a button that is busy.
    static let loading = LocalizedStringResource(
        "ds.state.loading",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken by VoiceOver for the spinner inside a button that is busy."
    )

    /// Spoken by VoiceOver for the padlock beside a course that is not open yet.
    static let locked = LocalizedStringResource(
        "ds.course.locked",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken by VoiceOver for the padlock beside a course that is not open yet."
    )

    /// The player's bone count, for example 320 bones. %lld is the number; bones are the in-game currency. The first form is for exactly 1.
    static func bones(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.bones",
            defaultValue: "\(count)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "The player's bone count, for example 320 bones. %lld is the number; bones are the in-game currency. The first form is for exactly 1."
        )
    }

    /// Name of the achievement for finishing a course for the first time.
    static let firstFinishTitle = LocalizedStringResource(
        "ds.achievement.first_finish",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the achievement for finishing a course for the first time."
    )

    /// What the first-finish achievement asks of the player.
    static let firstFinishDetail = LocalizedStringResource(
        "ds.achievement.first_finish.detail",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "What the first-finish achievement asks of the player."
    )

    /// Name of the achievement for tapping exactly on GO.
    static let perfectLaunchTitle = LocalizedStringResource(
        "ds.achievement.perfect_launch",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the achievement for tapping exactly on GO."
    )

    /// What the perfect-launch achievement asks of the player. %lld is how many times, for example 5.
    static func perfectLaunchDetail(_ goal: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.achievement.perfect_launch.detail",
            defaultValue: "\(goal)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What the perfect-launch achievement asks of the player. %lld is how many times, for example 5."
        )
    }

    /// Name of the achievement for riding cheetahs.
    static let cheetahRiderTitle = LocalizedStringResource(
        "ds.achievement.cheetah_rider",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the achievement for riding cheetahs."
    )

    /// What the cheetah-rider achievement asks of the player. %lld is how many times, for example 3.
    static func cheetahRiderDetail(_ goal: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.achievement.cheetah_rider.detail",
            defaultValue: "\(goal)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What the cheetah-rider achievement asks of the player. %lld is how many times, for example 3."
        )
    }

    /// Name of the achievement for getting past slow animals.
    static let slowpokeHopperTitle = LocalizedStringResource(
        "ds.achievement.slowpoke_hopper",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the achievement for getting past slow animals."
    )

    /// What the slowpoke-hopper achievement asks of the player. %lld is how many, for example 50.
    static func slowpokeHopperDetail(_ goal: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.achievement.slowpoke_hopper.detail",
            defaultValue: "\(goal)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What the slowpoke-hopper achievement asks of the player. %lld is how many, for example 50."
        )
    }

    /// Spoken by VoiceOver for a row of three stars. %lld is how many are filled, 0 to 3.
    static func starsEarned(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.stars.earned",
            defaultValue: "\(count)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken by VoiceOver for a row of three stars. %lld is how many are filled, 0 to 3."
        )
    }

    /// Tiny label above the speed meter in the Run screen's top bar. Capital letters, one word.
    static let speedLabel = LocalizedStringResource(
        "ds.hud.speed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Tiny label above the speed meter in the Run screen's top bar. Capital letters, one word."
    )

    /// Spoken by VoiceOver for the speed meter. %lld is the speed, where 100 is normal.
    static func speedAccessibility(_ percent: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.hud.speed_accessibility",
            defaultValue: "\(percent)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken by VoiceOver for the speed meter. %lld is the speed, where 100 is normal."
        )
    }

    /// Spoken by VoiceOver for the run clock. %@ is the time, for example 12.4 seconds.
    static func timeAccessibility(_ time: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.hud.time_accessibility",
            defaultValue: "\(time)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken by VoiceOver for the run clock. %@ is the time, for example 12.4 seconds."
        )
    }

    /// Spoken by VoiceOver for the thin bar under the speed meter. %lld is how far along the course the dog is.
    static func courseProgress(_ percent: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.hud.course_progress",
            defaultValue: "\(percent)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken by VoiceOver for the thin bar under the speed meter. %lld is how far along the course the dog is."
        )
    }

    /// Name of the first course, a grassy meadow.
    static let courseName1 = LocalizedStringResource(
        "ds.course.name.1",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the first course, a grassy meadow."
    )

    /// Name of the second course, a park with puddles.
    static let courseName2 = LocalizedStringResource(
        "ds.course.name.2",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the second course, a park with puddles."
    )

    /// Name of the third course, along a beach.
    static let courseName3 = LocalizedStringResource(
        "ds.course.name.3",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the third course, along a beach."
    )

    /// Name of the fourth course, in a jungle.
    static let courseName4 = LocalizedStringResource(
        "ds.course.name.4",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the fourth course, in a jungle."
    )

    /// Name of the fifth course, high in the trees.
    static let courseName5 = LocalizedStringResource(
        "ds.course.name.5",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the fifth course, high in the trees."
    )

    /// Spoken by VoiceOver before a hint about something that speeds the dog up. Paired with an up arrow, so colour is not the only sign.
    static let boostMark = LocalizedStringResource(
        "ds.prompt.boost_mark",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken by VoiceOver before a hint about something that speeds the dog up. Paired with an up arrow, so colour is not the only sign."
    )

    /// Spoken by VoiceOver before a hint about something that slows the dog down. Paired with a down arrow, so colour is not the only sign.
    static let slowMark = LocalizedStringResource(
        "ds.prompt.slow_mark",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken by VoiceOver before a hint about something that slows the dog down. Paired with a down arrow, so colour is not the only sign."
    )
}
