import Cache

struct RealSettingsRepository: SettingsRepository {
    private let store: any CachedObject<SettingsDTO>

    init(cacheProvider: any CacheProvider) {
        store = cacheProvider.makeCachedObject(fileName: "settings", defaultValue: SettingsDTO())
    }

    func settings() -> Settings {
        let dto = store.get()
        var settings = Settings()
        settings.soundEffects = dto.soundEffects
        settings.music = dto.music
        settings.haptics = dto.haptics
        settings.timingAssist = AssistChoice(rawValue: dto.timingAssist) ?? .standard
        settings.isTimingAssistChosen = dto.isTimingAssistChosen
        settings.autoHop = dto.autoHop
        settings.reduceMotion = dto.reduceMotion
        settings.theme = Theme(rawValue: dto.theme) ?? .system
        return settings
    }

    func save(_ settings: Settings) {
        let previous = store.get()
        store.update { dto in
            dto.soundEffects = settings.soundEffects
            dto.music = settings.music
            dto.haptics = settings.haptics
            dto.timingAssist = settings.timingAssist.rawValue
            // Choosing a different assist, even back to Standard, counts as a choice.
            dto.isTimingAssistChosen = settings.isTimingAssistChosen
                || settings.timingAssist.rawValue != previous.timingAssist
            dto.autoHop = settings.autoHop
            dto.reduceMotion = settings.reduceMotion
            dto.theme = settings.theme.rawValue
        }
    }
}
