import Foundation

enum JellyFruit: String, CaseIterable {
    case berry, peach, citrus

    var title: String {
        switch self {
        case .berry: "Berry"
        case .peach: "Peach"
        case .citrus: "Citrus"
        }
    }

    var symbol: String {
        switch self {
        case .berry: "🫐"
        case .peach: "🍑"
        case .citrus: "🍊"
        }
    }
}

enum JellyIngredient: String, Codable, CaseIterable {
    case fruit = "Fruit", syrup = "Syrup", pectin = "Pectin"
}

enum BeltDirection: String, Codable, CaseIterable {
    case right = "Right", down = "Down", left = "Left", up = "Up"

    var arrow: String {
        switch self {
        case .right: "arrow.right"
        case .down: "arrow.down"
        case .left: "arrow.left"
        case .up: "arrow.up"
        }
    }

    func next(from tile: Int) -> Int? {
        switch self {
        case .right: tile % JellyContract.columns == JellyContract.columns - 1 ? nil : tile + 1
        case .down: tile + JellyContract.columns < JellyContract.tileCount ? tile + JellyContract.columns : nil
        case .left: tile % JellyContract.columns == 0 ? nil : tile - 1
        case .up: tile >= JellyContract.columns ? tile - JellyContract.columns : nil
        }
    }
}

enum JellyPacker: String, Codable, CaseIterable {
    case compact = "Compact", rapid = "Rapid"

    var footprint: Int { self == .compact ? 1 : 3 }
    var secondsPerPack: Int { self == .compact ? 3 : 1 }
}

struct JellyLine: Codable, Equatable {
    var belts: [Int: BeltDirection] = [:]
    var ingredients = JellyIngredient.allCases
    var packer = JellyPacker.compact

    var footprint: Int { belts.count + packer.footprint }
}

struct JellyContract: Identifiable {
    static let columns = 7
    static let rows = 5
    static let tileCount = columns * rows
    static let feeds = [0, 14, 28]
    static let packingTile = 20
    static let workshops = [
        "Fruit Receiving", "Orchard Hall", "Copper Kettles", "Citrus Press", "Syrup Room",
        "Cooling Hall", "Pectin Lab", "Jelly Loft", "Packing Annex", "Dispatch Hall"
    ]

    let workshop: Int
    let number: Int
    var week: Int? = nil
    var id: String { week.map { "week-\($0)" } ?? "contract-\(workshop + 1)-\(number + 1)" }
    private var compactContract: Bool { (workshop + number) % 4 == 2 }
    var seconds: Int { 58 + 2 * (workshop % 4) + (number % 3) }
    var feedInterval: Int { (compactContract ? 7 : 3) + (workshop + number) % 2 }
    var targets: [Int] {
        let minimum = compactContract ? 4 : 8
        let variation = compactContract ? 3 : 4
        return JellyFruit.allCases.indices.map { minimum + (number + $0 * workshop) % variation }
    }

    var ingredientOrder: [JellyIngredient] {
        let orders: [[JellyIngredient]] = [
            [.fruit, .syrup, .pectin], [.fruit, .pectin, .syrup],
            [.syrup, .fruit, .pectin], [.syrup, .pectin, .fruit],
            [.pectin, .fruit, .syrup], [.pectin, .syrup, .fruit]
        ]
        return orders[(workshop + number) % orders.count]
    }

    // Central belt is shared. The outer feeds join in different columns.
    var referenceBelts: [Int: BeltDirection] {
        let upperJoin = 1 + (workshop + number) % 5
        let lowerJoin = 1 + (2 * workshop + number / 2) % 5
        var belts: [Int: BeltDirection] = [:]
        for tile in 15..<20 { belts[tile] = .right }
        for column in 1...upperJoin { belts[column] = column == upperJoin ? .down : .right }
        belts[7 + upperJoin] = .down
        for column in 1...lowerJoin { belts[28 + column] = column == lowerJoin ? .up : .right }
        belts[21 + lowerJoin] = .up
        return belts
    }

    var walls: Set<Int> {
        let line = referenceBelts
        let candidates = (0..<Self.tileCount).filter {
            line[$0] == nil && !Self.feeds.contains($0) && $0 != Self.packingTile
        }
        let offset = (3 * workshop + 2 * number) % candidates.count
        let count = 2 + workshop / 3 + number % 2
        return Set((0..<count).map { candidates[(offset + $0) % candidates.count] })
    }

    var budget: Int {
        let allowance = compactContract ? 0 : (workshop == 0 ? 2 : number % 2)
        return referenceBelts.count + referencePacker.footprint + allowance
    }
    private var referencePacker: JellyPacker { compactContract ? .compact : .rapid }
    var solution: JellyLine { JellyLine(belts: referenceBelts, ingredients: ingredientOrder, packer: referencePacker) }

    var starterLine: JellyLine {
        guard workshop == 0, number == 0, week == nil else { return JellyLine() }
        var starter = referenceBelts
        for tile in [7 + 1, 17, 21 + 1] { starter.removeValue(forKey: tile) }
        return JellyLine(belts: starter)
    }

    static let campaign = workshops.indices.map { workshop in
        (0..<10).map { JellyContract(workshop: workshop, number: $0) }
    }

    static func weekly(at date: Date) -> JellyContract {
        // Monday 00:00 UTC, with no dependency on locale or local time zone.
        let week = Int(floor((date.timeIntervalSince1970 - 345_600) / 604_800))
        let index = ((week % 100) + 100) % 100
        return JellyContract(workshop: index / 10, number: index % 10, week: week)
    }

    func isEditable(_ tile: Int) -> Bool {
        (0..<Self.tileCount).contains(tile) && !walls.contains(tile)
            && !Self.feeds.contains(tile) && tile != Self.packingTile
    }
}

struct JellyProgress: Codable, Equatable {
    private(set) var variants: [String: [String: JellyLine]] = [:]
    private(set) var stars: [String: Bool] = [:] // true records a zero-defect shipment

    enum Slot: String, CaseIterable { case a = "A", b = "B" }

    func line(_ slot: Slot, for contract: JellyContract) -> JellyLine? {
        variants[contract.id]?[slot.rawValue]
    }

    mutating func save(_ line: JellyLine, in slot: Slot, for contract: JellyContract) {
        variants[contract.id, default: [:]][slot.rawValue] = line
    }

    mutating func reward(for contract: JellyContract, perfect: Bool) -> Int {
        let previous = stars[contract.id]
        stars[contract.id] = (previous == true) || perfect
        return (previous == nil ? 60 : 0) + (perfect && previous != true ? 40 : 0)
    }
}

struct JellyRun: Equatable {
    struct Parcel: Equatable, Identifiable {
        let id: Int
        let fruit: Int
        var tile: Int
    }

    struct Output: Equatable, Identifiable {
        let id: Int
        let fruit: Int
        let tile: Int
        let rejected: Bool
    }

    enum Bottleneck: Equatable {
        case space, route(Int), recipe, packing
    }

    let paths: [[Int]]
    let fits: Bool
    var second = 0
    var packed = [0, 0, 0]
    var released = [0, 0, 0]
    var rejected = 0
    var idleSeconds = 0
    var blockedSeconds = 0
    var parcels: [Parcel] = []
    private var feedWaits = [0, 0, 0]
    private(set) var inPacker: Parcel?
    private(set) var packingEnds = 0
    private(set) var outputs: [Output] = []
    private(set) var waitingAtPacker = false
    private(set) var stalledTiles: Set<Int> = []

    init(contract: JellyContract, line: JellyLine) {
        fits = line.footprint <= contract.budget && line.belts.keys.allSatisfy(contract.isEditable)
        paths = JellyContract.feeds.map { feed in
            var tile = feed + 1
            var route = [tile]
            while let direction = line.belts[tile], let next = direction.next(from: tile) {
                if next == JellyContract.packingTile { return route }
                guard contract.isEditable(next), !route.contains(next) else { break }
                route.append(next)
                tile = next
            }
            return []
        }
    }

    var total: Int { packed.reduce(0, +) }
    var packsPerMinute: Double { second == 0 ? 0 : Double(total * 60) / Double(second) }

    func bottleneck(contract: JellyContract, line: JellyLine) -> Bottleneck? {
        if !fits { return .space }
        if let missing = paths.firstIndex(where: \.isEmpty) { return .route(missing) }
        if line.ingredients != contract.ingredientOrder { return .recipe }
        if blockedSeconds > 0 { return .packing }
        return nil
    }

    func canShip(_ contract: JellyContract) -> Bool {
        second == contract.seconds && zip(packed, contract.targets).allSatisfy { $0 >= $1 }
    }

    mutating func step(contract: JellyContract, line: JellyLine) {
        guard second < contract.seconds else { return }
        second += 1
        outputs = []
        stalledTiles = []
        guard fits else { idleSeconds += 1; return }

        let ready = parcels.indices.filter { parcels[$0].tile == paths[parcels[$0].fruit].last }
        let intake = inPacker == nil ? ready.first : nil
        for index in ready where index != intake { stalledTiles.insert(parcels[index].tile) }
        if let intake {
            inPacker = parcels.remove(at: intake)
            packingEnds = second + line.packer.secondsPerPack - 1
        }
        if let parcel = inPacker {
            if second == packingEnds {
                let defect = line.ingredients != contract.ingredientOrder
                if defect { rejected += 1 }
                else { packed[parcel.fruit] += 1 }
                outputs.append(Output(id: parcel.id, fruit: parcel.fruit, tile: JellyContract.packingTile, rejected: defect))
                inPacker = nil
            }
        } else {
            idleSeconds += 1
        }

        // Move downstream first. At a junction the older parcel keeps priority.
        let distance = parcels.map { parcel in
            let path = paths[parcel.fruit]
            return path.count - path.firstIndex(of: parcel.tile)!
        }
        var occupied = Set(parcels.map(\.tile))
        for index in parcels.indices.sorted(by: {
            distance[$0] == distance[$1] ? $0 < $1 : distance[$0] < distance[$1]
        }) where distance[index] > 1 {
            let path = paths[parcels[index].fruit]
            let target = path[path.count - distance[index] + 1]
            if occupied.insert(target).inserted {
                occupied.remove(parcels[index].tile)
                parcels[index].tile = target
            } else {
                stalledTiles.insert(parcels[index].tile)
            }
        }

        let feedPhase = (second - 1) % contract.feedInterval
        for fruit in paths.indices where released[fruit] < contract.targets[fruit] {
            // The outside lanes have a longer run. Offset the feeds to spread arrivals.
            guard feedPhase == (fruit == 0 ? 0 : 1), let first = paths[fruit].first else { continue }
            if !occupied.insert(first).inserted {
                feedWaits[fruit] += 1
                if feedWaits[fruit] == 3 {
                    rejected += 1 // A batch held for three release intervals is discarded.
                    outputs.append(Output(id: -(second * 3 + fruit), fruit: fruit, tile: JellyContract.feeds[fruit], rejected: true))
                    feedWaits[fruit] = 0
                }
                continue
            }
            feedWaits[fruit] = 0
            parcels.append(Parcel(id: second * 3 + fruit, fruit: fruit, tile: first))
            released[fruit] += 1
        }
        waitingAtPacker = ready.count > (intake == nil ? 0 : 1)
        if waitingAtPacker { blockedSeconds += 1 }
    }

    static func finish(contract: JellyContract, line: JellyLine) -> JellyRun {
        var run = Self(contract: contract, line: line)
        while run.second < contract.seconds { run.step(contract: contract, line: line) }
        return run
    }
}
