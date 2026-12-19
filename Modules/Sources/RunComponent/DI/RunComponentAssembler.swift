public final class RunComponentAssembler: Sendable {
    public let getLevels: any GetLevels = GetLevelsUseCase()
    public let startRun: any StartRun = StartRunUseCase()
    public let advanceRun: any AdvanceRun = AdvanceRunUseCase()
    public let tapInRun: any TapInRun = TapInRunUseCase()
    public let duckInRun: any DuckInRun = DuckInRunUseCase()

    public init() {}
}
