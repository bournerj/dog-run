protocol SettingsRepository: Sendable {
    func settings() -> Settings
    func save(_ settings: Settings)
}
