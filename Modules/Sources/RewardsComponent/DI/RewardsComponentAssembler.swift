import Cache

public final class RewardsComponentAssembler: Sendable {
    public let getAchievements: any GetAchievements
    public let recordRunRewards: any RecordRunRewards
    public let getShop: any GetShop
    public let buyItem: any BuyItem
    public let equipItem: any EquipItem

    public init(cacheProvider: any CacheProvider) {
        let repository = RealRewardsRepository(cacheProvider: cacheProvider)
        getAchievements = GetAchievementsUseCase(repository: repository)
        recordRunRewards = RecordRunRewardsUseCase(repository: repository)
        getShop = GetShopUseCase(repository: repository)
        buyItem = BuyItemUseCase(repository: repository)
        equipItem = EquipItemUseCase(repository: repository)
    }
}
