import Cache

public final class SettingsComponentAssembler: Sendable {
    public let getSettings: any GetSettings
    public let saveSettings: any SaveSettings

    public init(cacheProvider: any CacheProvider) {
        let repository = RealSettingsRepository(cacheProvider: cacheProvider)
        getSettings = GetSettingsUseCase(repository: repository)
        saveSettings = SaveSettingsUseCase(repository: repository)
    }
}
