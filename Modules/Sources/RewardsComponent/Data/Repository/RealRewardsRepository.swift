import Cache

struct RealRewardsRepository: RewardsRepository {
    private let store: any CachedObject<RewardsDTO>

    init(cacheProvider: any CacheProvider) {
        store = cacheProvider.makeCachedObject(fileName: "rewards", defaultValue: RewardsDTO())
    }

    func achievements() -> [Achievement] {
        let dto = store.get()
        return AchievementID.allCases.map { Achievement(id: $0, progress: dto.progress[$0.rawValue] ?? 0) }
    }

    func shop() -> ShopState {
        Self.shop(from: store.get())
    }

    func record(_ summary: RunSummary) -> RunReward {
        var reward = RunReward(runBones: 0, completed: [])
        store.update { dto in
            func add(_ id: AchievementID, _ amount: Int) {
                guard amount > 0 else { return }
                dto.progress[id.rawValue] = min(id.goal, (dto.progress[id.rawValue] ?? 0) + amount)
            }
            add(.firstFinish, 1)
            add(.perfectLaunch, summary.hitGoExactly ? 1 : 0)
            add(.cheetahRider, summary.cheetahRides)
            add(.slowpokeHopper, summary.hops)

            let finished = AchievementID.allCases.filter {
                (dto.progress[$0.rawValue] ?? 0) >= $0.goal && !dto.paid.contains($0.rawValue)
            }
            dto.paid.formUnion(finished.map(\.rawValue))

            let runBones = 10 + 5 * summary.stars
            reward = RunReward(runBones: runBones, completed: finished)
            dto.bones += reward.totalBones
        }
        return reward
    }

    func buy(_ item: ShopItemID) -> BuyResult {
        var result = BuyResult.bought
        store.update { dto in
            if Self.owns(dto, item) {
                result = .alreadyOwned
            } else if dto.bones < item.price {
                result = .notEnoughBones
            } else {
                dto.bones -= item.price
                dto.owned.insert(item.rawValue)
                dto.worn[item.category.rawValue] = item.rawValue
            }
        }
        return result
    }

    func equip(_ item: ShopItemID) {
        store.update { dto in
            guard Self.owns(dto, item) else { return }
            dto.worn[item.category.rawValue] = item.rawValue
        }
    }

    // MARK: Helpers

    private static func owns(_ dto: RewardsDTO, _ item: ShopItemID) -> Bool {
        item.price == 0 || dto.owned.contains(item.rawValue)
    }

    private static func shop(from dto: RewardsDTO) -> ShopState {
        let owned = Set(ShopItemID.allCases.filter { owns(dto, $0) })
        var outfit = Outfit()
        for category in ShopCategory.allCases {
            if let raw = dto.worn[category.rawValue], let item = ShopItemID(rawValue: raw), owned.contains(item) {
                outfit[category] = item
            }
        }
        return ShopState(bones: dto.bones, owned: owned, outfit: outfit)
    }
}
