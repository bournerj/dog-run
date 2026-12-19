import Cache

struct RealTipsRepository: TipsRepository {
    private let store: any CachedObject<TipsDTO>

    init(cacheProvider: any CacheProvider) {
        store = cacheProvider.makeCachedObject(fileName: "tips", defaultValue: TipsDTO())
    }

    func showOnce(_ tip: String) -> Bool {
        var isNew = false
        store.update { dto in
            isNew = dto.seen.insert(tip).inserted
        }
        return isNew
    }
}
