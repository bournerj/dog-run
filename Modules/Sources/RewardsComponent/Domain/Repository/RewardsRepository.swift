protocol RewardsRepository: Sendable {
    func achievements() -> [Achievement]
    func shop() -> ShopState
    func record(_ summary: RunSummary) -> RunReward
    func buy(_ item: ShopItemID) -> BuyResult
    /// Puts on something already owned; ignored otherwise.
    func equip(_ item: ShopItemID)
}
