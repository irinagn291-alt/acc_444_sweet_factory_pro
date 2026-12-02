import Foundation

let sweetFactoryName = "Sweet Factory"
let sfGroup = "group.com.sweetfactory.app"

#if DEBUG && targetEnvironment(simulator)
enum ScreenshotLaunch: String, CaseIterable {
    // Declaration order is the zero-based App Store screenshot index.
    case workshop
    case orderDesk = "jelly-order-desk"
    case productionFloor = "jelly-production-floor"
    case comparison = "blueprint-comparison"
    case recipeChest = "recipe-chest"
    case packingQueue = "shop-packing-queue"

    static let current: ScreenshotLaunch? = {
        let process = ProcessInfo.processInfo
        let arguments = process.arguments
        func value(after flag: String) -> String? {
            guard let index = arguments.firstIndex(of: flag),
                  arguments.indices.contains(index + 1) else { return nil }
            return arguments[index + 1]
        }

        if arguments.contains("-ReviewScreen") {
            return value(after: "-ReviewScreen").flatMap(ScreenshotLaunch.init(rawValue:))
        }
        guard arguments.contains("-AppStoreScreenshots")
                || process.environment["APPSTORE_SCREENSHOTS"] == "1" else { return nil }
        let selection = value(after: "-AppStoreScreenshotScreen")
            ?? process.environment["APPSTORE_SCREENSHOT_SCREEN"] ?? "0"
        guard let index = Int(selection), ScreenshotLaunch.allCases.indices.contains(index) else { return nil }
        return ScreenshotLaunch.allCases[index]
    }()

    var tab: Int {
        switch self {
        case .recipeChest: 3
        case .packingQueue: 2
        default: 0
        }
    }

    func connectedLine(for contract: JellyContract) -> JellyLine {
        var line = contract.starterLine
        line.belts[17] = .right // Row 3, column 4
        line.belts[8] = .down // Row 2, column 2
        line.belts[22] = .up // Row 4, column 2
        return line
    }

    func ledger(at now: Double) -> Vv {
        let berryCycle = Rk.all[0].seconds
        switch self {
        case .workshop:
            var ledger = Vv(now: now - berryCycle - 2)
            ledger.advance(now)
            return ledger
        case .recipeChest:
            var ledger = Vv(now: now - 8 * berryCycle - 2)
            for _ in 0..<3 { _ = ledger.merge(0, now) }
            _ = ledger.merge(1, now)
            return ledger
        case .packingQueue:
            // Pack both offers together, then advance four seconds into parcel two.
            let packedAt = now - (3 * 4 + 4)
            var ledger = Vv(now: packedAt - 7 * berryCycle)
            for (shop, quantity) in [(0, 3), (1, 4)] {
                if let order = ledger.orders.first(where: { !$0.daily && $0.shop == shop && $0.q == quantity }) {
                    _ = ledger.pack(order.id, packedAt)
                }
            }
            ledger.advance(now)
            return ledger
        case .comparison:
            var ledger = Vv(now: now)
            let contract = JellyContract.campaign[0][0]
            var line = connectedLine(for: contract)
            _ = ledger.saveJellyLine(line, slot: .a, contract: contract, now: now)
            line.packer = .rapid
            _ = ledger.shipJelly(line, contract: contract, now: now)
            _ = ledger.saveJellyLine(line, slot: .b, contract: contract, now: now)
            return ledger
        case .orderDesk, .productionFloor:
            return Vv(now: now)
        }
    }
}
#endif

struct WorkshopAudioGate {
    let silentQA: Bool

    init(arguments: [String]) {
        #if DEBUG && targetEnvironment(simulator)
        if ScreenshotLaunch.current != nil {
            silentQA = true
            return
        }
        #endif
        silentQA = arguments.contains("-silent-qa")
    }

    func allowsPlayback(enabled: Bool, active: Bool = true) -> Bool {
        enabled && active && !silentQA
    }
}

enum SweetFactoryLocalization {
    static let languages: Set<String> = ["en", "de", "fr", "it", "nl", "ja", "ko", "sv", "da", "nb", "fi", "es"]

    static func formattingLocale(preferredLanguages: [String], region: String?) -> Locale {
        for preference in preferredLanguages {
            let language = Locale.Language(identifier: preference)
            guard let code = language.languageCode?.identifier, languages.contains(code) else { continue }
            if language.region != nil { return Locale(identifier: preference) }
            if let region { return Locale(identifier: "\(code)-\(region)") }
            return Locale(identifier: code == "en" ? "en-US" : code)
        }
        return Locale(identifier: "en-US")
    }
}

var sweetFactoryLocale: Locale {
    SweetFactoryLocalization.formattingLocale(
        preferredLanguages: Locale.preferredLanguages, region: Locale.current.region?.identifier
    )
}

func lx(_ key: String) -> String { NSLocalizedString(key, comment: "") }

func localizedFormat(_ key: String, _ arguments: CVarArg...) -> String {
    String(format: lx(key), locale: sweetFactoryLocale, arguments: arguments)
}

func nm(_ number: Double) -> String {
    number.formatted(.number.precision(.fractionLength(0)).locale(sweetFactoryLocale))
}


struct Zq: Codable, Identifiable, Equatable {
    var id = UUID().uuidString
    var r: Int
    var t: Double
}
struct Jp: Codable, Identifiable, Equatable {
    var id: String
    var shop: Int
    var r: Int
    var q: Int
    var pay: Int
    var limit: Double
    var began: Double? = nil
    var end: Double? = nil
    var status = 0 // offered, packing, ready, delivered, expired
    var daily = false
}
struct Rk: Identifiable {
    var id: Int; var title: String; var glyph: String; var seconds: Double; var worth: Double
    static let all: [Rk] = [
        .init(id:0,title:"Berry jelly",glyph:"🍬",seconds:9,worth:5),
        .init(id:1,title:"Peach drop",glyph:"🍑",seconds:14,worth:9),
        .init(id:2,title:"Cloud meringue",glyph:"☁️",seconds:20,worth:15),
        .init(id:3,title:"Rose macaron",glyph:"🌸",seconds:28,worth:24),
        .init(id:4,title:"Cocoa truffle",glyph:"🍫",seconds:36,worth:36),
        .init(id:5,title:"Vanilla cupcake",glyph:"🧁",seconds:45,worth:52),
        .init(id:6,title:"Rainbow cake",glyph:"🍰",seconds:56,worth:74),
        .init(id:7,title:"Celebration tart",glyph:"🎂",seconds:70,worth:105)]
}
struct Vv: Codable, Equatable {
    var version = 1
    var coins = 120.0
    var last: Double
    var edited: Double
    var lines: [Zq]
    var stock = Array(repeating:0, count:8)
    var seen = [0]
    var speed = 0
    var packing = 0
    var orders: [Jp] = []
    var day = ""
    var sequence = 0
    var shipped = 0
    var made = 0
    var away = 0.0
    var event = ""
    var eventMade = 0
    var eventShipped = 0
    var eventClaimed = false
    var skins = [0]
    var skin = 0
    var notices = false
    var cloud = false
    var jellyProgress: JellyProgress?
    init(now: Double = Date().timeIntervalSince1970) {
        last = now; edited = now; lines = [.init(r:0,t:now)]
        offers(now)
    }
    var rate: Double { lines.reduce(0) { $0 + Rk.all[$1.r].worth / cycle($1.r) } }
    func cycle(_ r: Int) -> Double { Rk.all[r].seconds / (1 + Double(speed) * 0.18) }
    var speedCost: Int { 160 * (speed + 1) * (speed + 1) }
    var lineCost: Int { 240 * lines.count * lines.count }
    var packCost: Int { 210 * (packing + 1) * (packing + 1) }
    var nextCost: Int { min(speed < 8 ? speedCost : Int.max, lines.count < 4 ? lineCost : Int.max, packing < 5 ? packCost : Int.max) }
    static func calendar(_ now: Double) -> (String,String,Int) {
        let date = Date(timeIntervalSince1970:now)
        var cal = Calendar(identifier:.gregorian); cal.timeZone = TimeZone(secondsFromGMT:0)!
        let c = cal.dateComponents([.year,.month,.day], from:date)
        return (String(format:"%04d-%02d-%02d",c.year!,c.month!,c.day!),String(format:"%04d-%02d",c.year!,c.month!),c.day!)
    }
    static func eventStart(_ now: Double) -> Date {
        var cal = Calendar(identifier:.gregorian); cal.timeZone = TimeZone(secondsFromGMT:0)!
        let d = Date(timeIntervalSince1970:now)
        let start = cal.date(from:cal.dateComponents([.year,.month], from:d))!
        return cal.date(byAdding:.month,value:1,to:start)!
    }
    mutating func offers(_ now: Double) {
        let c = Self.calendar(now)
        if event != c.1 { event = c.1; eventMade = 0; eventShipped = 0; eventClaimed = false }
        if day != c.0 {
            day = c.0
            orders.removeAll { $0.daily && $0.status != 1 && $0.status != 2 }
            var cal = Calendar(identifier:.gregorian); cal.timeZone = TimeZone(secondsFromGMT:0)!
            let midnight = cal.startOfDay(for:Date(timeIntervalSince1970:now)).timeIntervalSince1970 + 86400
            for i in 0..<3 {
                let r = seen[(i + c.2) % seen.count]
                let q = 3 + i * 2
                orders.append(.init(id:"d-\(day)-\(i)",shop:i,r:r,q:q,pay:Int(Rk.all[r].worth)*q+30,limit:midnight,daily:true))
            }
        }
        orders.removeAll { !$0.daily && $0.status >= 3 }
        while orders.filter({ !$0.daily }).count < 3 {
            let r = seen[sequence % seen.count]
            let q = 3 + sequence % 4
            orders.append(.init(id:"m-\(sequence)-\(UUID().uuidString)",shop:sequence%4,r:r,q:q,pay:Int(Rk.all[r].worth)*q+15,limit:now+43200))
            sequence += 1
        }
    }
    @discardableResult mutating func advance(_ now: Double) -> Double {
        guard now >= last else { return 0 }
        let dt = now-last
        let earned = rate * dt
        coins += earned
        let oldMonth = Self.calendar(last).1
        let current = Self.calendar(now)
        if oldMonth != current.1 { event = current.1; eventMade = 0; eventShipped = 0; eventClaimed = false }
        for i in lines.indices {
            let step = cycle(lines[i].r)
            let count = Int(min(1_000_000_000, floor(max(0,now-lines[i].t)/step)))
            if count > 0 {
                stock[lines[i].r] += count; made += count
                if current.2 <= 7 {
                    var cal = Calendar(identifier:.gregorian); cal.timeZone = TimeZone(secondsFromGMT:0)!
                    let monthStart = cal.date(from:cal.dateComponents([.year,.month],from:Date(timeIntervalSince1970:now)))!.timeIntervalSince1970
                    eventMade += Int(floor((now-max(lines[i].t,monthStart))/step))
                }
                lines[i].t += Double(count)*step
            }
        }
        for i in orders.indices {
            if orders[i].status < 3 && now > orders[i].limit {
                if orders[i].status == 1 || orders[i].status == 2 { stock[orders[i].r] += orders[i].q }
                orders[i].status = 4
            } else if orders[i].status == 1, let end = orders[i].end, now >= end { orders[i].status = 2 }
        }
        last = now; offers(now)
        return earned
    }
    mutating func merge(_ r: Int, _ now: Double) -> Bool {
        guard now >= last else { return false }
        advance(now)
        guard r < 7, stock[r] >= 2 else { return false }
        stock[r] -= 2; stock[r+1] += 1
        if !seen.contains(r+1) { seen.append(r+1); seen.sort() }
        edited = now; return true
    }
    mutating func assign(_ id: String, _ r: Int, _ now: Double) {
        guard now >= last else { return }
        advance(now)
        guard seen.contains(r), let i = lines.firstIndex(where:{$0.id == id}) else { return }
        lines[i].r = r; lines[i].t = now; edited = now
    }
    mutating func buy(_ k: Int, _ now: Double) -> Bool {
        guard now >= last else { return false }
        advance(now)
        let cost = k == 0 ? speedCost : k == 1 ? lineCost : packCost
        guard coins >= Double(cost), (k != 0 || speed < 8), (k != 1 || lines.count < 4), (k != 2 || packing < 5) else { return false }
        coins -= Double(cost)
        switch k { case 0: speed += 1; for i in lines.indices { lines[i].t = now }
        case 1: lines.append(.init(r:0,t:now))
        default: packing += 1 }
        edited = now; return true
    }
    mutating func pack(_ id: String, _ now: Double) -> Bool {
        guard now >= last else { return false }
        advance(now)
        guard let i = orders.firstIndex(where:{$0.id == id}), orders[i].status == 0, stock[orders[i].r] >= orders[i].q else { return false }
        let start = max(now, orders.filter{$0.status == 1}.compactMap(\.end).max() ?? now)
        let end = e8(orders[i],now)
        guard end < orders[i].limit else { return false }
        stock[orders[i].r] -= orders[i].q
        orders[i].began = start; orders[i].end = end; orders[i].status = 1; edited = now; return true
    }
    func e8(_ o: Jp,_ n: Double) -> Double { max(n,orders.filter{$0.status == 1}.compactMap(\.end).max() ?? n) + Double(o.q)*4/(1+Double(packing)*0.25) }
    mutating func deliver(_ id: String, _ now: Double) -> Bool {
        guard now >= last else { return false }
        advance(now)
        guard let i = orders.firstIndex(where:{$0.id == id}), orders[i].status == 2 else { return false }
        coins += Double(orders[i].pay); orders[i].status = 3; shipped += 1
        if Self.calendar(now).2 <= 7 { eventShipped += 1 }
        edited = now; offers(now); return true
    }
    mutating func decoration(_ k: Int, _ now: Double) -> Bool {
        guard now >= last else { return false }
        advance(now)
        if !skins.contains(k) { guard coins >= 300 else { return false }; coins -= 300; skins.append(k) }
        skin = k; edited = now; return true
    }
    mutating func claim(_ now: Double) -> Bool {
        guard now >= last else { return false }
        advance(now)
        guard Self.calendar(now).2 <= 7, eventMade >= 120, eventShipped >= 3, !eventClaimed else { return false }
        eventClaimed = true; coins += 500; edited = now; return true
    }
    mutating func saveJellyLine(_ line: JellyLine, slot: JellyProgress.Slot, contract: JellyContract, now: Double) -> Bool {
        guard now >= last else { return false }
        var progress = jellyProgress ?? JellyProgress()
        progress.save(line, in: slot, for: contract)
        jellyProgress = progress
        edited = now
        return true
    }

    mutating func shipJelly(_ line: JellyLine, contract: JellyContract, now: Double) -> Bool {
        guard now >= last else { return false }
        if contract.week != nil, JellyContract.weekly(at: Date(timeIntervalSince1970: now)).id != contract.id { return false }
        let run = JellyRun.finish(contract: contract, line: line)
        guard run.canShip(contract) else { return false }
        var progress = jellyProgress ?? JellyProgress()
        let reward = progress.reward(for: contract, perfect: run.rejected == 0)
        guard reward > 0 else { return false }
        coins += Double(reward)
        jellyProgress = progress
        edited = now
        return true
    }

    var valid: Bool {
        coins.isFinite && coins >= 0 && stock.count == 8 && stock.allSatisfy{$0 >= 0} && !lines.isEmpty && lines.count <= 4 && lines.allSatisfy{(0..<8).contains($0.r) && $0.t.isFinite} && !seen.isEmpty && seen.allSatisfy{(0..<8).contains($0)} && (0...8).contains(speed) && (0...5).contains(packing) && last.isFinite && orders.allSatisfy{(0..<8).contains($0.r) && $0.q > 0}
    }
}
