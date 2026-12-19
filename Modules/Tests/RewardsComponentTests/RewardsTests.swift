import CacheTest
import Testing
@testable import RewardsComponent

@Suite struct RewardsTests {
    private let sut = RewardsComponentAssembler(cacheProvider: TestCacheProvider())

    private func summary(
        stars: Int = 1, perfect: Bool = false, rides: Int = 0, hops: Int = 0
    ) -> RunSummary {
        RunSummary(stars: stars, hitGoExactly: perfect, cheetahRides: rides, hops: hops)
    }

    @Test func startsWithNothingDone() {
        #expect(sut.getAchievements().allSatisfy { $0.progress == 0 && !$0.isDone })
        #expect(sut.getShop().bones == 0)
    }

    @Test func firstFinishPaysItsRewardOnce() {
        let first = sut.recordRunRewards(summary(stars: 2))
        #expect(first.completed == [.firstFinish])
        #expect(first.runBones == 20)
        #expect(first.totalBones == 40)

        let second = sut.recordRunRewards(summary(stars: 2))
        #expect(second.completed.isEmpty)
        #expect(sut.getShop().bones == 60)
    }

    @Test func progressAddsUpAndIsCapped() {
        _ = sut.recordRunRewards(summary(perfect: true, rides: 2, hops: 30))
        _ = sut.recordRunRewards(summary(perfect: true, rides: 5, hops: 30))

        let byID = Dictionary(uniqueKeysWithValues: sut.getAchievements().map { ($0.id, $0) })
        #expect(byID[.perfectLaunch]?.progress == 2)
        #expect(byID[.cheetahRider]?.isDone == true)
        #expect(byID[.cheetahRider]?.progress == 3)
        #expect(byID[.slowpokeHopper]?.isDone == true)
    }

    @Test func buyingSpendsBonesAndPutsTheItemOn() {
        _ = sut.recordRunRewards(summary(stars: 3, hops: 50)) // 25 + 20 + 50 = 95

        #expect(sut.buyItem(.lagoon) == .bought)
        let shop = sut.getShop()
        #expect(shop.bones == 15)
        #expect(shop.outfit.collar == .lagoon)
        #expect(shop.owned.contains(.lagoon))
    }

    @Test func cannotBuyWhatIsTooDearOrAlreadyOwned() {
        #expect(sut.buyItem(.cap) == .notEnoughBones)
        #expect(sut.buyItem(.hibiscus) == .alreadyOwned)
        #expect(sut.getShop().bones == 0)
    }

    @Test func equippingNeedsOwningFirst() {
        sut.equipItem(.cap)
        #expect(sut.getShop().outfit.gear == .noGear)

        _ = sut.recordRunRewards(summary(stars: 3, hops: 50))
        _ = sut.buyItem(.mango)
        sut.equipItem(.hibiscus)
        #expect(sut.getShop().outfit.collar == .hibiscus)
        sut.equipItem(.mango)
        #expect(sut.getShop().outfit.collar == .mango)
    }
}
