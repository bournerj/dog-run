import RewardsComponent
import SwiftUI

/// Builds the Shop. `onOutfitChanged` hears every change to what Biscuit
/// wears, and `onClose` the back button.
public struct ShopUIAssembler {
    private let getShop: any GetShop
    private let buyItem: any BuyItem
    private let equipItem: any EquipItem

    public init(getShop: any GetShop, buyItem: any BuyItem, equipItem: any EquipItem) {
        self.getShop = getShop
        self.buyItem = buyItem
        self.equipItem = equipItem
    }

    public func makeShopScreen(onOutfitChanged: @escaping (Outfit) -> Void, onClose: @escaping () -> Void) -> some View {
        ShopScreen(
            viewModel: RealShopViewModel(
                getShop: getShop,
                buyItem: buyItem,
                equipItem: equipItem,
                onOutfitChanged: onOutfitChanged
            ),
            onClose: onClose
        )
    }
}
