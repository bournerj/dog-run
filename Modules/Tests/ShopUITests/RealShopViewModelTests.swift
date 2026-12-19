import CacheTest
import RewardsComponent
import Testing
@testable import ShopUI

@Suite struct RealShopViewModelTests {
    private let components = RewardsComponentAssembler(cacheProvider: TestCacheProvider())

    private func makeSUT(onOutfitChanged: @escaping (Outfit) -> Void = { _ in }) -> RealShopViewModel {
        RealShopViewModel(
            getShop: components.getShop,
            buyItem: components.buyItem,
            equipItem: components.equipItem,
            onOutfitChanged: onOutfitChanged
        )
    }

    private func earn(stars: Int = 3, hops: Int = 50) {
        // 10 + 15 + 20 + 50 = 95 bones.
        _ = components.recordRunRewards(RunSummary(stars: stars, hitGoExactly: false, cheetahRides: 0, hops: hops))
    }

    @Test func startsWithTheStandardOutfitAndNothingToBuy() {
        let sut = makeSUT()

        #expect(sut.state.worn == Outfit())
        #expect(sut.state.action == .none)
    }

    @Test func tryingOnSomethingTooDearSaysHowManyBonesAreMissing() {
        earn(stars: 1, hops: 0) // 15 + 20 = 35
        let sut = makeSUT()

        sut.select(.lagoon)

        #expect(sut.state.trying.collar == .lagoon)
        #expect(sut.state.worn.collar == .hibiscus)
        #expect(sut.state.action == .needMore(.lagoon, missing: 45))
    }

    @Test func buyingPutsItOnAndTellsTheApp() {
        earn()
        var told: [Outfit] = []
        let sut = makeSUT { told.append($0) }

        sut.select(.lagoon)
        #expect(sut.state.action == .buy(.lagoon))
        sut.buy()

        #expect(sut.state.worn.collar == .lagoon)
        #expect(sut.state.bones == 15)
        #expect(sut.state.action == .none)
        #expect(told.last?.collar == .lagoon)
    }

    @Test func ownedThingsGoOnAtOnce() {
        earn()
        let sut = makeSUT()
        sut.select(.mango)
        sut.buy()
        var told: [Outfit] = []
        let again = makeSUT { told.append($0) }

        again.select(.hibiscus)

        #expect(again.state.worn.collar == .hibiscus)
        #expect(told.last?.collar == .hibiscus)
    }

    @Test func tryingOnAnotherItemDropsTheEarlierOne() {
        earn(stars: 1, hops: 0)
        let sut = makeSUT()

        sut.select(.shades)
        sut.select(.cream)

        #expect(sut.state.trying.gear == .noGear)
        #expect(sut.state.trying.fur == .cream)
    }
}
