struct SettingsDTO: Codable, Sendable, Equatable {
    var soundEffects = true
    var music = true
    var haptics = true
    var timingAssist = "standard"
    var isTimingAssistChosen = false
    var autoHop = false
    var reduceMotion = false
    var theme = "system"

    init() {}

    // Settings added later must not make an older saved file unreadable.
    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = SettingsDTO()
        soundEffects = try c.decodeIfPresent(Bool.self, forKey: .soundEffects) ?? d.soundEffects
        music = try c.decodeIfPresent(Bool.self, forKey: .music) ?? d.music
        haptics = try c.decodeIfPresent(Bool.self, forKey: .haptics) ?? d.haptics
        timingAssist = try c.decodeIfPresent(String.self, forKey: .timingAssist) ?? d.timingAssist
        isTimingAssistChosen = try c.decodeIfPresent(Bool.self, forKey: .isTimingAssistChosen) ?? d.isTimingAssistChosen
        autoHop = try c.decodeIfPresent(Bool.self, forKey: .autoHop) ?? d.autoHop
        reduceMotion = try c.decodeIfPresent(Bool.self, forKey: .reduceMotion) ?? d.reduceMotion
        theme = try c.decodeIfPresent(String.self, forKey: .theme) ?? d.theme
    }
}
