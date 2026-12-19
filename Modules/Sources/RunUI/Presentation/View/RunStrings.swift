import Foundation

/// Every piece of user-visible text in RunUI, as a typed key into
/// `Resources/Localizable.xcstrings`. The English text lives only in that
/// catalog. Views refer to these constants and never write text themselves.
///
/// Key naming: `<module>.<screen or area>.<element>`, lower case, with
/// underscores between words.
enum RunStrings {
    /// Spoken by VoiceOver for the whole Run screen, which the player taps to jump.
    static let playArea = LocalizedStringResource(
        "run.play_area",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken by VoiceOver for the whole Run screen, which the player taps to jump."
    )

    /// Spoken by VoiceOver after Play area. Explains that a double-tap makes the dog jump.
    static let playAreaHint = LocalizedStringResource(
        "run.play_area_hint",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken by VoiceOver after Play area. Explains that a double-tap makes the dog jump."
    )

    /// Huge word shown when the run starts, after 3, 2, 1.
    static let go = LocalizedStringResource(
        "run.countdown.go",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Huge word shown when the run starts, after 3, 2, 1."
    )

    /// Hint under GO!. Tapping right now gives the dog a launch boost of 50% more speed.
    static let launchHint = LocalizedStringResource(
        "run.countdown.launch_hint",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint under GO!. Tapping right now gives the dog a launch boost of 50% more speed."
    )

    /// Spoken by VoiceOver during the 3, 2, 1 before a run starts.
    static let countdownHint = LocalizedStringResource(
        "run.countdown.hint",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken by VoiceOver during the 3, 2, 1 before a run starts."
    )

    /// Hint at the bottom of the Run screen when a snail is coming. Tapping makes the dog jump over it.
    static let snailAhead = LocalizedStringResource(
        "run.prompt.snail",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint at the bottom of the Run screen when a snail is coming. Tapping makes the dog jump over it."
    )

    /// Hint at the bottom of the Run screen when a turtle is coming. Tapping makes the dog jump over it.
    static let turtleAhead = LocalizedStringResource(
        "run.prompt.turtle",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint at the bottom of the Run screen when a turtle is coming. Tapping makes the dog jump over it."
    )

    /// Hint at the bottom of the Run screen when a hanging sloth is coming. Holding the screen makes the dog duck under it.
    static let slothAhead = LocalizedStringResource(
        "run.prompt.sloth",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint at the bottom of the Run screen when a hanging sloth is coming. Holding the screen makes the dog duck under it."
    )

    /// Hint at the bottom of the Run screen when food on the ground is coming. Running into it gives a speed boost.
    static let foodAhead = LocalizedStringResource(
        "run.prompt.food",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint at the bottom of the Run screen when food on the ground is coming. Running into it gives a speed boost."
    )

    /// Hint at the bottom of the Run screen when a treadmill is coming. Running onto it gives a speed boost.
    static let treadmillAhead = LocalizedStringResource(
        "run.prompt.treadmill",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint at the bottom of the Run screen when a treadmill is coming. Running onto it gives a speed boost."
    )

    /// Hint at the bottom of the Run screen when food floating in the air is coming. Jumping makes the dog catch it for a speed boost.
    static let foodAirAhead = LocalizedStringResource(
        "run.prompt.food_air",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint at the bottom of the Run screen when food floating in the air is coming. Jumping makes the dog catch it for a speed boost."
    )

    /// Hint at the bottom of the Run screen when a cheetah is coming. Running into it puts the dog on its back for a long rest.
    static let cheetahAhead = LocalizedStringResource(
        "run.prompt.cheetah",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint at the bottom of the Run screen when a cheetah is coming. Running into it puts the dog on its back for a long rest."
    )

    /// Hint at the bottom of the Run screen while the dog rides a cheetah. %lld is the seconds left, with a short s for seconds right after it and no space.
    static func riding(_ seconds: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "run.prompt.riding",
            defaultValue: "\(seconds)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Hint at the bottom of the Run screen while the dog rides a cheetah. %lld is the seconds left, with a short s for seconds right after it and no space."
        )
    }

    /// Spoken by VoiceOver while the dog rides a cheetah. %lld is the seconds left.
    static func ridingAccessibility(_ seconds: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "run.prompt.riding_accessibility",
            defaultValue: "\(seconds)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken by VoiceOver while the dog rides a cheetah. %lld is the seconds left."
        )
    }

    /// Brief praise shown and spoken when the dog got past a slow-down without touching it.
    static let dodged = LocalizedStringResource(
        "run.outcome.dodged",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Brief praise shown and spoken when the dog got past a slow-down without touching it."
    )

    /// Brief feedback shown and spoken when the dog ran into a slow-down.
    static let hit = LocalizedStringResource(
        "run.outcome.hit",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Brief feedback shown and spoken when the dog ran into a slow-down."
    )

    /// Brief praise shown and spoken when the dog ran into a speed-up.
    static let collected = LocalizedStringResource(
        "run.outcome.collected",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Brief praise shown and spoken when the dog ran into a speed-up."
    )

    /// Hint shown when the run is paused in front of a low obstacle until the player taps. Used by the Wait for me setting.
    static let waitingJump = LocalizedStringResource(
        "run.prompt.waiting_jump",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint shown when the run is paused in front of a low obstacle until the player taps. Used by the Wait for me setting."
    )

    /// Hint shown when the run is paused in front of a hanging obstacle until the player taps. Used by the Wait for me setting.
    static let waitingDuck = LocalizedStringResource(
        "run.prompt.waiting_duck",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint shown when the run is paused in front of a hanging obstacle until the player taps. Used by the Wait for me setting."
    )

    /// Headline of the card shown when the run is paused.
    static let pauseTitle = LocalizedStringResource(
        "run.pause.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Headline of the card shown when the run is paused."
    )

    /// Line under Paused. %1$@ is the course name, %2$@ the time so far, for example 0:12.4, %3$lld how much of the course is done.
    static func pauseDetail(_ course: String, _ time: String, _ percent: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "run.pause.detail",
            defaultValue: "\(course) \(time) \(percent)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Line under Paused. %1$@ is the course name, %2$@ the time so far, for example 0:12.4, %3$lld how much of the course is done."
        )
    }

    /// Button on the pause card that carries on with the run.
    static let resume = LocalizedStringResource(
        "run.pause.resume",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button on the pause card that carries on with the run."
    )

    /// Button on the pause card that starts the course again.
    static let restart = LocalizedStringResource(
        "run.pause.restart",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button on the pause card that starts the course again."
    )

    /// Button on the pause card that leaves the run and goes to Home.
    static let quit = LocalizedStringResource(
        "run.pause.quit",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button on the pause card that leaves the run and goes to Home."
    )

    /// Headline of the first-run card that explains the controls.
    static let tutorialTitle = LocalizedStringResource(
        "run.tutorial.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Headline of the first-run card that explains the controls."
    )

    /// First tip on the how-to-play card.
    static let tutorialStep1 = LocalizedStringResource(
        "run.tutorial.step1",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "First tip on the how-to-play card."
    )

    /// Second tip on the how-to-play card.
    static let tutorialStep2 = LocalizedStringResource(
        "run.tutorial.step2",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Second tip on the how-to-play card."
    )

    /// Third tip on the how-to-play card.
    static let tutorialStep3 = LocalizedStringResource(
        "run.tutorial.step3",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Third tip on the how-to-play card."
    )

    /// Button on the how-to-play card that closes it and starts the run.
    static let tutorialDone = LocalizedStringResource(
        "run.tutorial.done",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button on the how-to-play card that closes it and starts the run."
    )
}
