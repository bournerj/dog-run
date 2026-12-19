// The public API of this component.

public protocol GetAchievements: Sendable {
    func callAsFunction() -> [Achievement]
}

/// Pays bones for a finished run and counts it towards achievements.
public protocol RecordRunRewards: Sendable {
    func callAsFunction(_ summary: RunSummary) -> RunReward
}

public protocol GetShop: Sendable {
    func callAsFunction() -> ShopState
}

public protocol BuyItem: Sendable {
    func callAsFunction(_ item: ShopItemID) -> BuyResult
}

public protocol EquipItem: Sendable {
    func callAsFunction(_ item: ShopItemID)
}
