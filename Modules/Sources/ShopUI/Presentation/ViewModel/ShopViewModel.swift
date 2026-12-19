import Observation
import RewardsComponent

public struct ShopScreenState: Equatable {
    public enum Action: Equatable {
        /// Everything shown is already owned.
        case none
        case buy(ShopItemID)
        case needMore(ShopItemID, missing: Int)
    }

    public var bones: Int
    public var owned: Set<ShopItemID>
    /// What Biscuit is really wearing.
    public var worn: Outfit
    /// What is shown on him now: `worn`, plus an item being tried on.
    public var trying: Outfit
    public var action: Action
}

public protocol ShopViewModel: AnyObject, Observable {
    var state: ShopScreenState { get }
    /// Reads the latest bones and belongings.
    func load()
    /// Tapping a tile: owned things go on at once, others are tried on.
    func select(_ item: ShopItemID)
    /// Buys the item being tried on, and puts it on.
    func buy()
}
