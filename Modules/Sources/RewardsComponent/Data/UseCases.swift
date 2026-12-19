struct GetAchievementsUseCase: GetAchievements {
    let repository: any RewardsRepository
    func callAsFunction() -> [Achievement] { repository.achievements() }
}

struct RecordRunRewardsUseCase: RecordRunRewards {
    let repository: any RewardsRepository
    func callAsFunction(_ summary: RunSummary) -> RunReward { repository.record(summary) }
}

struct GetShopUseCase: GetShop {
    let repository: any RewardsRepository
    func callAsFunction() -> ShopState { repository.shop() }
}

struct BuyItemUseCase: BuyItem {
    let repository: any RewardsRepository
    func callAsFunction(_ item: ShopItemID) -> BuyResult { repository.buy(item) }
}

struct EquipItemUseCase: EquipItem {
    let repository: any RewardsRepository
    func callAsFunction(_ item: ShopItemID) { repository.equip(item) }
}
