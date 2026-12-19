struct GetSettingsUseCase: GetSettings {
    let repository: any SettingsRepository

    func callAsFunction() -> Settings {
        repository.settings()
    }
}

struct SaveSettingsUseCase: SaveSettings {
    let repository: any SettingsRepository

    func callAsFunction(_ settings: Settings) {
        repository.save(settings)
    }
}
