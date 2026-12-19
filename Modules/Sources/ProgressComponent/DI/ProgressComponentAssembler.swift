import Cache

public final class ProgressComponentAssembler: Sendable {
    public let getProgress: any GetProgress
    public let recordRunResult: any RecordRunResult
    public let showTipOnce: any ShowTipOnce

    public init(cacheProvider: any CacheProvider) {
        let repository = RealProgressRepository(cacheProvider: cacheProvider)
        getProgress = GetProgressUseCase(repository: repository)
        recordRunResult = RecordRunResultUseCase(repository: repository)
        showTipOnce = ShowTipOnceUseCase(repository: RealTipsRepository(cacheProvider: cacheProvider))
    }
}
