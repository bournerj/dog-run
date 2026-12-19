import Foundation

/// Every piece of user-visible text in SettingsUI, as a typed key into
/// `Resources/Localizable.xcstrings`. The English text lives only in that
/// catalog. Views refer to these constants and never write text themselves.
///
/// Key naming: `<module>.<screen or area>.<element>`, lower case, with
/// underscores between words.
enum SettingsStrings {
    /// Title of the Settings screen.
    static let title = LocalizedStringResource(
        "settings.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Settings screen."
    )

    /// Heading above the switches for sound effects, music and haptics. Shown in capital letters.
    static let soundAndTouch = LocalizedStringResource(
        "settings.section.sound_and_touch",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading above the switches for sound effects, music and haptics. Shown in capital letters."
    )

    /// Switch that turns the game's sound effects on or off.
    static let soundEffects = LocalizedStringResource(
        "settings.sound_effects",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Switch that turns the game's sound effects on or off."
    )

    /// Switch that turns the game's music on or off.
    static let music = LocalizedStringResource(
        "settings.music",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Switch that turns the game's music on or off."
    )

    /// Switch that turns vibration feedback on or off. Haptics are small taps felt through the phone.
    static let haptics = LocalizedStringResource(
        "settings.haptics",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Switch that turns vibration feedback on or off. Haptics are small taps felt through the phone."
    )

    /// Heading above the options that make the game easier to play. Shown in capital letters.
    static let accessibility = LocalizedStringResource(
        "settings.section.accessibility",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading above the options that make the game easier to play. Shown in capital letters."
    )

    /// Row that opens a list of ways to make jumping and ducking more forgiving. Also the title of that list.
    static let timingAssist = LocalizedStringResource(
        "settings.timing_assist",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Row that opens a list of ways to make jumping and ducking more forgiving. Also the title of that list."
    )

    /// Switch that makes the dog jump or duck by itself to clear every slow-down.
    static let autoHop = LocalizedStringResource(
        "settings.auto_hop",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Switch that makes the dog jump or duck by itself to clear every slow-down."
    )

    /// Switch that calms the game's movement, such as camera shake, for people sensitive to motion.
    static let reduceMotion = LocalizedStringResource(
        "settings.reduce_motion",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Switch that calms the game's movement, such as camera shake, for people sensitive to motion."
    )

    /// Note under the accessibility options, explaining the Auto-hop switch. A boost is a speed-up such as food.
    static let autoHopNote = LocalizedStringResource(
        "settings.auto_hop_note",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Note under the accessibility options, explaining the Auto-hop switch. A boost is a speed-up such as food."
    )

    /// Heading above the theme choice. Shown in capital letters.
    static let appearance = LocalizedStringResource(
        "settings.section.appearance",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading above the theme choice. Shown in capital letters."
    )

    /// Name of the theme choice, read aloud by VoiceOver. The choice is light, dark, or following the device.
    static let theme = LocalizedStringResource(
        "settings.theme",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the theme choice, read aloud by VoiceOver. The choice is light, dark, or following the device."
    )

    /// Theme choice that follows the device's light or dark setting.
    static let themeSystem = LocalizedStringResource(
        "settings.theme.system",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Theme choice that follows the device's light or dark setting."
    )

    /// Theme choice that is always light.
    static let themeLight = LocalizedStringResource(
        "settings.theme.light",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Theme choice that is always light."
    )

    /// Theme choice that is always dark.
    static let themeDark = LocalizedStringResource(
        "settings.theme.dark",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Theme choice that is always dark."
    )

    /// Timing assist choice with no extra help.
    static let assistStandard = LocalizedStringResource(
        "settings.assist.standard",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Timing assist choice with no extra help."
    )

    /// Explains the Standard timing assist. The dodge window is how much time the player has to jump or duck.
    static let assistStandardDetail = LocalizedStringResource(
        "settings.assist.standard_detail",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Explains the Standard timing assist. The dodge window is how much time the player has to jump or duck."
    )

    /// Timing assist choice that gives more time to jump or duck.
    static let assistWide = LocalizedStringResource(
        "settings.assist.wide",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Timing assist choice that gives more time to jump or duck."
    )

    /// Explains the Wide timing assist.
    static let assistWideDetail = LocalizedStringResource(
        "settings.assist.wide_detail",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Explains the Wide timing assist."
    )

    /// Timing assist choice where the game stops at each obstacle until the player acts.
    static let assistWaitForMe = LocalizedStringResource(
        "settings.assist.wait_for_me",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Timing assist choice where the game stops at each obstacle until the player acts."
    )

    /// Explains the Wait for me timing assist.
    static let assistWaitForMeDetail = LocalizedStringResource(
        "settings.assist.wait_for_me_detail",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Explains the Wait for me timing assist."
    )

    /// Note under the list of timing assists. VoiceOver and Switch Control are Apple accessibility features and keep their names.
    static let assistNote = LocalizedStringResource(
        "settings.assist.note",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Note under the list of timing assists. VoiceOver and Switch Control are Apple accessibility features and keep their names."
    )
}
