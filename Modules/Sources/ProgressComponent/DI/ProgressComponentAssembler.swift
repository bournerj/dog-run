import Cache

public final class ProgressComponentAssembler: Sendable {
    public let getProgress: any GetProgress
    public let recordRunResult: any RecordRunResult

    public init(cacheProvider: any CacheProvider) {
        let repository = RealProgressRepository(cacheProvider: cacheProvider)
        getProgress = GetProgressUseCase(repository: repository)
        recordRunResult = RecordRunResultUseCase(repository: repository)
    }
}
