struct RewardsDTO: Codable, Sendable, Equatable {
    var bones = 0
    /// How far along each achievement is, by raw id.
    var progress: [String: Int] = [:]
    /// Achievements already paid out.
    var paid: Set<String> = []
    var owned: Set<String> = []
    /// What is worn, by category raw value.
    var worn: [String: String] = [:]

    init() {}

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        bones = try c.decodeIfPresent(Int.self, forKey: .bones) ?? 0
        progress = try c.decodeIfPresent([String: Int].self, forKey: .progress) ?? [:]
        paid = try c.decodeIfPresent(Set<String>.self, forKey: .paid) ?? []
        owned = try c.decodeIfPresent(Set<String>.self, forKey: .owned) ?? []
        worn = try c.decodeIfPresent([String: String].self, forKey: .worn) ?? [:]
    }
}
