import Observation
import RewardsComponent

@Observable
final class RealShopViewModel: ShopViewModel {
    private(set) var state: ShopScreenState

    @ObservationIgnored private let getShop: any GetShop
    @ObservationIgnored private let buyItem: any BuyItem
    @ObservationIgnored private let equipItem: any EquipItem
    /// Told whenever what Biscuit wears changes, so the rest of the app can show it.
    @ObservationIgnored private let onOutfitChanged: (Outfit) -> Void
    @ObservationIgnored private var pending: ShopItemID?

    init(
        getShop: any GetShop,
        buyItem: any BuyItem,
        equipItem: any EquipItem,
        onOutfitChanged: @escaping (Outfit) -> Void
    ) {
        self.getShop = getShop
        self.buyItem = buyItem
        self.equipItem = equipItem
        self.onOutfitChanged = onOutfitChanged
        state = Self.makeState(getShop(), pending: nil)
    }

    func load() {
        state = Self.makeState(getShop(), pending: pending)
    }

    func select(_ item: ShopItemID) {
        let shop = getShop()
        if shop.owned.contains(item) {
            if pending?.category == item.category { pending = nil }
            equipItem(item)
            onOutfitChanged(getShop().outfit)
        } else {
            pending = item
        }
        state = Self.makeState(getShop(), pending: pending)
    }

    func buy() {
        guard let item = pending, buyItem(item) == .bought else { return }
        pending = nil
        let shop = getShop()
        onOutfitChanged(shop.outfit)
        state = Self.makeState(shop, pending: nil)
    }

    private static func makeState(_ shop: ShopState, pending: ShopItemID?) -> ShopScreenState {
        var trying = shop.outfit
        var action = ShopScreenState.Action.none
        if let pending, !shop.owned.contains(pending) {
            trying[pending.category] = pending
            action = shop.bones >= pending.price
                ? .buy(pending)
                : .needMore(pending, missing: pending.price - shop.bones)
        }
        return ShopScreenState(bones: shop.bones, owned: shop.owned, worn: shop.outfit, trying: trying, action: action)
    }
}
