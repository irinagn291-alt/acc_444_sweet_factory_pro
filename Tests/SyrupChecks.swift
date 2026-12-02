import XCTest
#if os(iOS)
import UIKit
#endif

final class Yx: XCTestCase {
    let t = 1793577600.0
    func testProductionIsExactAndIdempotent() {
        var a = Vv(now:t); let before = a.coins
        let earned = a.advance(t+3600)
        XCTAssertEqual(earned,2000,accuracy:0.00001)
        XCTAssertEqual(a.coins,before+earned,accuracy:0.00001)
        XCTAssertEqual(a.stock[0],400)
        XCTAssertEqual(a.advance(t+3600),0)
        XCTAssertEqual(a.stock[0],400)
        XCTAssertEqual(a.advance(t-100),0)
        XCTAssertEqual(a.last,t+3600)
    }
    func testFrequentAndOfflineTicksAgree() {
        var a = Vv(now:t); var b = a
        for i in 1...400 { a.advance(t+Double(i)) }
        b.advance(t+400)
        XCTAssertEqual(a.coins,b.coins,accuracy:0.00001)
        XCTAssertEqual(a.stock,b.stock)
        XCTAssertEqual(a.lines,b.lines)
    }
    func testBackwardClockCannotRestartProductionOrSpend() {
        var a = Vv(now:t); a.advance(t+3600); let snapshot = a
        a.assign(a.lines[0].id,0,t)
        XCTAssertFalse(a.merge(0,t)); XCTAssertFalse(a.buy(0,t))
        XCTAssertFalse(a.pack(a.orders[0].id,t)); XCTAssertFalse(a.decoration(1,t))
        XCTAssertEqual(a,snapshot)
        a.advance(t+3600); XCTAssertEqual(a.stock,snapshot.stock)
    }
    func testMergesUnlockAllRecipesAndRespectStock() {
        var a = Vv(now:t); a.stock[0] = 128
        for r in 0..<7 { while a.stock[r] >= 2 { XCTAssertTrue(a.merge(r,t)) } }
        XCTAssertEqual(a.seen,Array(0...7)); XCTAssertEqual(a.stock[7],1)
        XCTAssertFalse(a.merge(7,t)); XCTAssertFalse(a.merge(0,t))
        let id = a.lines[0].id; a.assign(id,7,t); XCTAssertEqual(a.lines[0].r,7)
    }
    func testUpgradesChargeOnceAndUseOldRateFirst() {
        var a = Vv(now:t); a.coins = 10000
        let old = a.rate; let cost = a.speedCost
        XCTAssertTrue(a.buy(0,t+10))
        XCTAssertEqual(a.coins,10000+old*10-Double(cost),accuracy:0.00001)
        XCTAssertGreaterThan(a.rate,old)
        XCTAssertTrue(a.buy(1,t+10)); XCTAssertEqual(a.lines.count,2)
        a.coins = 0; XCTAssertFalse(a.buy(2,t+10))
    }
    func testPackingQueueDeadlinesAndNoDuplicateDelivery() {
        var a = Vv(now:t); a.stock[0] = 100
        let ids = Array(a.orders.prefix(2)).map(\.id)
        XCTAssertTrue(a.pack(ids[0],t)); XCTAssertTrue(a.pack(ids[1],t))
        let first = a.orders.first{$0.id == ids[0]}!
        let second = a.orders.first{$0.id == ids[1]}!
        XCTAssertEqual(second.began,first.end)
        XCTAssertFalse(a.deliver(ids[0],t))
        a.advance(second.end!+1)
        XCTAssertTrue(a.deliver(ids[0],second.end!+1))
        XCTAssertFalse(a.deliver(ids[0],second.end!+1))
        XCTAssertEqual(a.shipped,1)
        let saved = a.stock
        var late = first; late.id = "too-late"; late.status = 0; late.began = nil; late.end = nil; late.limit = second.end!+2
        a.orders.append(late)
        XCTAssertFalse(a.pack(late.id,second.end!+1)); XCTAssertEqual(a.stock,saved)
    }
    func testExpiredParcelRefundsReservedSweets() {
        var a = Vv(now:t); a.stock[0] = 20; a.lines[0].r = 7
        let o = a.orders[0]; XCTAssertTrue(a.pack(o.id,t))
        XCTAssertEqual(a.stock[0],20-o.q)
        a.advance(o.limit+1); XCTAssertEqual(a.stock[0],20)
        XCTAssertFalse(a.deliver(o.id,o.limit+1))
        a.advance(o.limit+2); XCTAssertEqual(a.stock[0],20)
    }
    func testDailySeasonAndSaveRoundTrip() throws {
        var a = Vv(now:t)
        XCTAssertEqual(a.orders.filter(\.daily).count,3)
        a.offers(t); XCTAssertEqual(a.orders.filter(\.daily).count,3)
        a.advance(t+86401); XCTAssertEqual(a.orders.filter(\.daily).count,3)
        a.eventMade = 120; a.eventShipped = 3
        XCTAssertTrue(a.claim(t+86401)); XCTAssertFalse(a.claim(t+86401))
        let data = try JSONEncoder().encode(a)
        let b = try JSONDecoder().decode(Vv.self,from:data)
        XCTAssertEqual(a,b); XCTAssertTrue(b.valid)
        a.advance(Vv.eventStart(t).timeIntervalSince1970)
        XCTAssertFalse(a.eventClaimed)
    }
    func testEveryJellyContractHasDeterministicZeroDefectSolution() {
        let campaign = JellyContract.campaign
        XCTAssertEqual(campaign.map(\.count), Array(repeating: 10, count: 10))
        let contracts = campaign.flatMap { $0 }
        XCTAssertEqual(Set(contracts.map(\.id)).count, 100)
        for contract in contracts {
            let line = contract.solution
            var stepped = JellyRun(contract: contract, line: line)
            for _ in 0..<contract.seconds {
                stepped.step(contract: contract, line: line)
                XCTAssertEqual(Set(stepped.parcels.map(\.tile)).count, stepped.parcels.count, contract.id)
            }
            XCTAssertEqual(stepped, JellyRun.finish(contract: contract, line: line), contract.id)
            XCTAssertTrue(stepped.canShip(contract), contract.id)
            XCTAssertEqual(stepped.packed, contract.targets, contract.id)
            XCTAssertEqual(stepped.rejected, 0, contract.id)
            XCTAssertGreaterThan(stepped.packsPerMinute, 0, contract.id)
        }
    }

    func testBottlenecksAndJellyProgressRoundTrip() throws {
        let contract = JellyContract.campaign[0][0]
        let good = contract.solution
        var slow = good
        slow.packer = .compact
        let backedUp = JellyRun.finish(contract: contract, line: slow)
        XCTAssertEqual(backedUp.bottleneck(contract: contract, line: slow), .packing)
        XCTAssertGreaterThan(backedUp.blockedSeconds, 0)
        XCTAssertFalse(backedUp.canShip(contract))
        var wrong = good
        wrong.ingredients.reverse()
        let badRecipe = JellyRun.finish(contract: contract, line: wrong)
        XCTAssertGreaterThan(badRecipe.rejected, 0)
        XCTAssertEqual(badRecipe.bottleneck(contract: contract, line: wrong), .recipe)
        XCTAssertEqual(badRecipe.total, 0)
        var crowded = good
        for tile in 0..<JellyContract.tileCount where contract.isEditable(tile) && crowded.belts[tile] == nil {
            crowded.belts[tile] = .right
        }
        let oversized = JellyRun.finish(contract: contract, line: crowded)
        XCTAssertEqual(oversized.bottleneck(contract: contract, line: crowded), .space)
        XCTAssertFalse(oversized.canShip(contract))
        let starter = JellyRun(contract: contract, line: contract.starterLine)
        XCTAssertEqual(starter.bottleneck(contract: contract, line: contract.starterLine), .route(0))

        var ledger = Vv(now: t)
        XCTAssertTrue(ledger.saveJellyLine(slow, slot: .a, contract: contract, now: t))
        XCTAssertTrue(ledger.saveJellyLine(good, slot: .b, contract: contract, now: t))
        XCTAssertFalse(ledger.shipJelly(slow, contract: contract, now: t))
        XCTAssertTrue(ledger.shipJelly(good, contract: contract, now: t))
        XCTAssertFalse(ledger.shipJelly(good, contract: contract, now: t))
        XCTAssertEqual(ledger.coins, 220)
        let data = try JSONEncoder().encode(ledger)
        let restored = try JSONDecoder().decode(Vv.self, from: data)
        XCTAssertEqual(restored.jellyProgress?.line(.a, for: contract), slow)
        XCTAssertEqual(restored.jellyProgress?.line(.b, for: contract), good)
        XCTAssertEqual(restored.jellyProgress?.stars[contract.id], true)
        var legacySave = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        legacySave.removeValue(forKey: "jellyProgress")
        XCTAssertNil(try JSONDecoder().decode(Vv.self, from: JSONSerialization.data(withJSONObject: legacySave)).jellyProgress)
    }

    func testWeeklyBlueprintChangesAtMondayMidnightUTC() {
        let monday = Date(timeIntervalSince1970: 345_600 + 604_800 * 3000)
        let current = JellyContract.weekly(at: monday)
        let previous = JellyContract.weekly(at: monday.addingTimeInterval(-1))
        let sameWeek = JellyContract.weekly(at: monday.addingTimeInterval(604_799))
        XCTAssertNotEqual(previous.id, current.id)
        XCTAssertEqual(current.id, sameWeek.id)
        XCTAssertEqual(current.walls, sameWeek.walls)
        XCTAssertEqual(current.targets, sameWeek.targets)
        XCTAssertEqual(current.solution, sameWeek.solution)
        XCTAssertTrue(JellyRun.finish(contract: current, line: current.solution).canShip(current))
        var ledger = Vv(now: monday.timeIntervalSince1970)
        XCTAssertFalse(ledger.shipJelly(previous.solution, contract: previous, now: monday.timeIntervalSince1970))
    }

    func testTier1LocaleResolutionAndContentIDs() {
        let locales = ["en-US", "en-GB", "en-CA", "fr-CA", "en-AU", "de-DE", "fr-FR", "it-IT", "nl-NL",
                       "ja-JP", "ko-KR", "sv-SE", "da-DK", "nb-NO", "fi-FI", "es-ES"]
        for identifier in locales {
            let actual = SweetFactoryLocalization.formattingLocale(preferredLanguages: [identifier], region: "US")
            let expected = Locale(identifier: identifier)
            XCTAssertEqual(actual.identifier, expected.identifier, identifier)
            XCTAssertEqual(actual.region, expected.region, identifier)
        }
        let fallback = SweetFactoryLocalization.formattingLocale(preferredLanguages: ["ru-RU", "zh-CN"], region: "RU")
        XCTAssertEqual(fallback.identifier, Locale(identifier: "en-US").identifier)
        let secondary = SweetFactoryLocalization.formattingLocale(preferredLanguages: ["ru-RU", "fr-CA"], region: "RU")
        XCTAssertEqual(secondary.identifier, Locale(identifier: "fr-CA").identifier)
        let region = SweetFactoryLocalization.formattingLocale(preferredLanguages: ["en"], region: "GB")
        XCTAssertEqual(region.region?.identifier, "GB")
        XCTAssertEqual(Rk.all.map(\.id), Array(0...7))
        let expected = (1...10).flatMap { workshop in (1...10).map { "contract-\(workshop)-\($0)" } }
        XCTAssertEqual(JellyContract.campaign.flatMap { $0 }.map(\.id), expected)
    }

    #if os(iOS)
    func nav(_ app: XCUIApplication,_ title: String) -> XCUIElement { app.descendants(matching:.any).matching(NSPredicate(format:"label == %@",title)).firstMatch }
    func capture(_ name: String) {
        let a = XCTAttachment(screenshot:XCUIApplication().screenshot()); a.name = name; a.lifetime = .keepAlways; add(a)
    }
    func testBrandInExport() {
        let app = XCUIApplication()
        app.launchArguments = ["-silent-qa", "-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]
        app.launch()
        let skip = app.buttons["onboarding-skip"]
        if skip.exists { skip.tap() }
        XCTAssertTrue(app.staticTexts["Sweet Factory"].waitForExistence(timeout: 12))
        app.buttons["Settings"].tap()
        let exporter = app.buttons["Export file"]
        XCTAssertTrue(exporter.waitForExistence(timeout: 5))
        exporter.tap()
        let save = app.buttons["Save"].firstMatch
        XCTAssertTrue(save.waitForExistence(timeout: 8))
        capture("export-picker")
        save.tap()
        let status = app.staticTexts["file-transfer-status"]
        XCTAssertTrue(status.waitForExistence(timeout: 20), "The exporter never returned to Settings")
        XCTAssertEqual(status.label, "File exported")
        XCTAssertFalse(save.exists)
        capture("export-dismissed")

        app.buttons["Import file"].tap()
        tryOpenExportedRecord(in: app)
        let imported = app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", "Imported save:")).firstMatch
        XCTAssertTrue(imported.waitForExistence(timeout: 12))
        let keep = app.buttons["Keep this device"]
        for _ in 0..<3 where !keep.isHittable { app.swipeUp() }
        XCTAssertTrue(imported.isHittable)
        XCTAssertTrue(app.buttons["Use imported save"].exists)
        capture("import-reviewed")
        keep.tap()
        app.buttons["Done"].tap()

        app.descendants(matching: .any)["open-contracts"].firstMatch.tap()
        app.descendants(matching: .any)["contract-1-1"].firstMatch.tap()
        let packer = app.buttons["packer-menu"]
        XCTAssertTrue(packer.waitForExistence(timeout: 8))
        XCTAssertEqual(packer.label, "Packer: Compact")
        capture("packer-label-final")
    }

    private func tryOpenExportedRecord(in app: XCUIApplication) {
        let record = app.descendants(matching: .any).matching(
            NSPredicate(format: "label BEGINSWITH %@", "Sweet Factory - Records")
        ).firstMatch
        if !record.waitForExistence(timeout: 4) {
            let deviceName = UIDevice.current.userInterfaceIdiom == .pad ? "On My iPad" : "On My iPhone"
            let onDevice = app.descendants(matching: .any)[deviceName].firstMatch
            if !onDevice.exists {
                let browse = app.buttons["Browse"].firstMatch
                if browse.exists { browse.tap() }
            }
            if onDevice.waitForExistence(timeout: 5), onDevice.isHittable { onDevice.tap() }
        }
        XCTAssertTrue(record.waitForExistence(timeout: 10), "The actual export is missing from Files")
        record.tap()
    }

    func testRestoreExportAndNarrowPacker() {
        let app = XCUIApplication()
        app.launchArguments = ["-silent-qa", "-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]
        app.launch()
        if app.buttons["onboarding-skip"].waitForExistence(timeout: 5) { app.buttons["onboarding-skip"].tap() }
        XCTAssertTrue(app.staticTexts["Sweet Factory"].waitForExistence(timeout: 12))

        nav(app, "Recipes").tap()
        let merge = app.buttons["merge-0"]
        let peach = app.staticTexts["Peach drop"]
        XCTAssertTrue(merge.waitForExistence(timeout: 5))
        XCTAssertFalse(peach.exists)

        nav(app, "Workshop").tap()
        app.buttons["Settings"].tap()
        tapVisible(app.buttons["Export file"], in: app)
        let save = app.buttons["Save"].firstMatch
        XCTAssertTrue(save.waitForExistence(timeout: 10))
        save.tap()
        let status = app.staticTexts["file-transfer-status"]
        XCTAssertTrue(status.waitForExistence(timeout: 20))
        XCTAssertEqual(status.label, "File exported")
        app.buttons["Done"].tap()

        nav(app, "Recipes").tap()
        expectation(for: NSPredicate(format: "enabled == true"), evaluatedWith: merge)
        waitForExpectations(timeout: 30)
        tapVisible(merge, in: app)
        XCTAssertTrue(peach.waitForExistence(timeout: 5))
        for _ in 0..<3 where !peach.isHittable { app.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(peach.isHittable)
        capture("restore-mutated-peach")

        nav(app, "Workshop").tap()
        app.buttons["Settings"].tap()
        tapVisible(app.buttons["Import file"], in: app)
        tryOpenExportedRecord(in: app)
        let use = app.buttons["Use imported save"]
        XCTAssertTrue(use.waitForExistence(timeout: 12))
        let settings = app.collectionViews.firstMatch
        let imported = settings.staticTexts.containing(
            NSPredicate(format: "label BEGINSWITH %@", "Imported save:")
        ).firstMatch
        XCTAssertTrue(imported.exists)
        if !use.isHittable {
            settings.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.86)).press(
                forDuration: 0.08,
                thenDragTo: settings.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.60))
            )
        }
        XCTAssertTrue(use.isHittable)
        XCTAssertTrue(imported.isHittable)
        capture("restore-apply-json")
        use.tap()
        XCTAssertTrue(use.waitForNonExistence(timeout: 8))
        app.buttons["Done"].tap()
        nav(app, "Recipes").tap()
        XCTAssertTrue(merge.waitForExistence(timeout: 5))
        XCTAssertFalse(peach.exists)

        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["Settings"].waitForExistence(timeout: 10))
        nav(app, "Recipes").tap()
        XCTAssertTrue(merge.waitForExistence(timeout: 5))
        XCTAssertFalse(peach.exists)
        let locked = app.staticTexts["A sweet discovery awaits"].firstMatch
        for _ in 0..<3 where !locked.isHittable { app.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(locked.isHittable)
        capture("restore-persisted-after-launch")

        nav(app, "Workshop").tap()
        app.descendants(matching: .any)["open-contracts"].firstMatch.tap()
        app.descendants(matching: .any)["contract-1-1"].firstMatch.tap()
        let packer = app.buttons["packer-menu"]
        XCTAssertTrue(packer.waitForExistence(timeout: 8))
        for _ in 0..<4 where !packer.isHittable { app.scrollViews.firstMatch.swipeUp() }
        XCTAssertTrue(packer.isHittable)
        XCTAssertEqual(packer.label, "Packer: Compact")
        capture("narrow-packer-compact")
        packer.tap()
        app.buttons["Rapid"].tap()
        XCTAssertEqual(packer.label, "Packer: Rapid")
        capture("narrow-packer-rapid")
    }

    func testFirstLaunchOnboarding() {
        let app = XCUIApplication()
        let normal = ["-silent-qa", "-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]
        app.launchArguments = normal + ["-reset-onboarding-qa"]
        app.launch()
        let title = app.staticTexts["onboarding-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 20))
        XCTAssertEqual(title.label, "Jelly takes shape")
        XCTAssertTrue(app.staticTexts["Sweet Factory"].exists)
        capture("onboarding-1-mold")

        swipeOnboarding(app, forward: true)
        XCTAssertEqual(title.label, "Set the belts in motion")
        capture("onboarding-2-rollers")
        swipeOnboarding(app, forward: false)
        XCTAssertEqual(title.label, "Jelly takes shape")
        app.buttons["onboarding-next"].tap()
        XCTAssertEqual(title.label, "Set the belts in motion")
        swipeOnboarding(app, forward: true)
        XCTAssertEqual(title.label, "Fill your first ticket")
        capture("onboarding-3-ticket")
        app.buttons["onboarding-back"].tap()
        XCTAssertEqual(title.label, "Set the belts in motion")
        app.buttons["onboarding-next"].tap()
        swipeOnboarding(app, forward: true)
        XCTAssertTrue(app.buttons["belt-17"].waitForExistence(timeout: 8))
        tapVisible(app.buttons["belt-17"], in: app)
        XCTAssertTrue(app.buttons["belt-17"].label.hasPrefix("Right"))
        capture("onboarding-first-order-action")
        app.terminate()
        app.launchArguments = normal
        app.launch()
        let workshop = app.descendants(matching: .any)["open-contracts"].firstMatch
        XCTAssertTrue(workshop.waitForExistence(timeout: 8))
        XCTAssertFalse(title.exists)
        app.terminate()

        app.launchArguments = normal + ["-reset-onboarding-qa"]
        app.launch()
        XCTAssertTrue(app.buttons["onboarding-skip"].waitForExistence(timeout: 8))
        app.buttons["onboarding-skip"].tap()
        XCTAssertTrue(workshop.waitForExistence(timeout: 8))
        app.terminate()
        app.launchArguments = normal
        app.launch()
        XCTAssertTrue(workshop.waitForExistence(timeout: 8))
        XCTAssertFalse(title.exists)
    }

    private func swipeOnboarding(_ app: XCUIApplication, forward: Bool) {
        let distance = min(208, app.frame.width * 0.53) / app.frame.width
        let left = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5 - distance / 2, dy: 0.42))
        let right = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5 + distance / 2, dy: 0.42))
        let start = forward ? right : left
        let end = forward ? left : right
        start.press(forDuration: 0.10, thenDragTo: end, withVelocity: XCUIGestureVelocity(rawValue: 104), thenHoldForDuration: 0.35)
    }

    func testJellyContractJourney() {
        let app = XCUIApplication()
        app.launchArguments = ["-silent-qa", "-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]
        app.launch()
        let open = app.descendants(matching: .any)["open-contracts"].firstMatch
        XCTAssertTrue(open.waitForExistence(timeout: 20))
        open.tap()
        XCTAssertTrue(app.staticTexts["Order desk"].waitForExistence(timeout: 5))
        capture("diorama-order-desk")
        app.descendants(matching: .any)["contract-1-1"].firstMatch.tap()

        tapVisible(app.buttons["belt-17"], in: app)
        tapVisible(app.buttons["tool-Down"], in: app)
        tapVisible(app.buttons["belt-8"], in: app)
        tapVisible(app.buttons["tool-Up"], in: app)
        tapVisible(app.buttons["belt-22"], in: app)
        tapVisible(app.buttons["contract-step"], in: app)
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", "Simulation · 1/")).firstMatch.exists)
        let play = app.buttons["contract-play"]
        tapVisible(play, in: app)
        XCTAssertEqual(play.label, "Pause line")
        let clock = app.staticTexts["simulation-clock"]
        let progressed = NSPredicate { _, _ in
            let components = clock.label.split(whereSeparator: { !$0.isNumber })
            return components.first.flatMap { Int($0) }.map { $0 >= 10 } ?? false
        }
        expectation(for: progressed, evaluatedWith: nil)
        waitForExpectations(timeout: 8)
        tapVisible(play, in: app)
        captureBoard("diorama-live-parcels", in: app)
        tapVisible(app.buttons["contract-run"], in: app)
        let bottleneck = app.descendants(matching: .any)["contract-bottleneck"].firstMatch
        XCTAssertTrue(bottleneck.exists)
        XCTAssertTrue(bottleneck.label.contains("Bottleneck at the packer")
                      || app.staticTexts["Bottleneck at the packer"].exists)
        XCTAssertFalse(app.buttons["contract-ship"].isEnabled)
        captureBoard("contract-A-packer-bottleneck", in: app)
        tapVisible(app.buttons["Save A"], in: app)
        tapVisible(app.buttons["packer-menu"], in: app)
        app.buttons["Rapid"].tap()
        tapVisible(app.buttons["ingredient-0"], in: app)
        app.buttons["Pectin"].tap()
        for _ in 0..<12 where !app.staticTexts["Rejected: 1"].exists {
            tapVisible(app.buttons["contract-step"], in: app)
        }
        XCTAssertTrue(app.staticTexts["Rejected: 1"].exists)
        captureBoard("diorama-reject-chute", in: app)
        tapVisible(app.buttons["ingredient-0"], in: app)
        app.buttons["Fruit"].tap()
        tapVisible(app.buttons["contract-run"], in: app)
        tapVisible(app.buttons["contract-ship"], in: app)
        XCTAssertTrue(app.staticTexts["Zero-defect shipment"].exists)
        captureBoard("contract-B-shipped", in: app)
        tapVisible(app.buttons["Save B"], in: app)
        tapVisible(app.buttons["Compare A and B"], in: app)
        XCTAssertTrue(app.staticTexts["Variant A"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Variant B"].exists)
        capture("contract-compare-variants")

        app.terminate()
        app.launch()
        open.tap()
        app.descendants(matching: .any)["contract-1-1"].firstMatch.tap()
        tapVisible(app.buttons["Compare A and B"], in: app)
        XCTAssertTrue(app.staticTexts["Variant A"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Variant B"].exists)
    }

    func testPackAndDeliverExistingOrder() {
        let app = XCUIApplication()
        app.launchArguments = ["-silent-qa", "-AppleLanguages", "(en-US)", "-AppleLocale", "en_US"]
        app.launch()
        let orders = app.tabBars.buttons["Orders"].firstMatch
        if orders.waitForExistence(timeout: 4) { orders.tap() }
        else { nav(app, "Orders").tap() }
        let pack = app.buttons.matching(identifier: "packOrder").matching(NSPredicate(format: "enabled == true")).firstMatch
        XCTAssertTrue(pack.waitForExistence(timeout: 40))
        tapVisible(pack, in: app)
        let queue = app.buttons["Packing queue"]
        if queue.exists { tapVisible(queue, in: app) }
        capture("existing-order-packing")
        let deliver = app.buttons["deliverOrder"].firstMatch
        XCTAssertTrue(deliver.waitForExistence(timeout: 30))
        tapVisible(deliver, in: app)
        XCTAssertTrue(app.staticTexts["The conveyor is quiet"].waitForExistence(timeout: 5))
        XCTAssertFalse(deliver.exists)
        capture("existing-order-delivered")
    }

    private func captureBoard(_ name: String, in app: XCUIApplication) {
        let boardTop = app.buttons["belt-0"]
        let candidate = app.scrollViews.firstMatch
        for _ in 0..<3 where boardTop.frame.minY < 120 && candidate.isHittable { candidate.swipeDown() }
        capture(name)
    }

    private func tapVisible(_ element: XCUIElement, in app: XCUIApplication) {
        let scroll = app.scrollViews.firstMatch
        for _ in 0..<4 where !element.isHittable { scroll.swipeUp() }
        for _ in 0..<4 where !element.isHittable { scroll.swipeDown() }
        XCTAssertTrue(element.isHittable, "Could not reach \(element)")
        element.tap()
    }

    func testNativeJourney() {
        let app = XCUIApplication(); app.launchArguments = ["-silent-qa", "-AppleLanguages","(en-US)","-AppleLocale","en_US"]; app.launch()
        XCTAssertTrue(app.staticTexts["Sweet Factory"].waitForExistence(timeout:15)); capture("01-workshop")
        nav(app,"Upgrades").tap(); capture("02-upgrade-tree")
        nav(app,"Recipes").tap(); capture("03-recipe-chest")
        let merge = app.buttons["merge-0"]
        let canMerge = NSPredicate(format:"enabled == true")
        expectation(for:canMerge,evaluatedWith:merge); waitForExpectations(timeout:30)
        merge.tap(); XCTAssertTrue(app.staticTexts["Peach drop"].waitForExistence(timeout:3)); capture("04-discovery")
        nav(app,"Orders").tap()
        let pack = app.buttons.matching(identifier: "packOrder").matching(NSPredicate(format: "enabled == true")).firstMatch
        XCTAssertTrue(pack.waitForExistence(timeout: 40))
        tapVisible(pack, in: app)
        capture("05-packing-queue")
        let deliver = app.buttons["deliverOrder"].firstMatch
        XCTAssertTrue(deliver.waitForExistence(timeout:35))
        tapVisible(deliver, in: app)
        capture("06-order-delivered")
        nav(app,"Workshop").tap(); app.buttons["Settings"].tap()
        let settingsBrand = app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", "Sweet Factory ·")).firstMatch
        for _ in 0..<2 where !settingsBrand.isHittable { app.swipeUp() }
        XCTAssertTrue(settingsBrand.isHittable)
        capture("07-settings")
        let reminder = app.switches["Local reminders"]
        if reminder.isHittable {
            reminder.coordinate(withNormalizedOffset: CGVector(dx: 0.90, dy: 0.5)).tap()
            let spring = XCUIApplication(bundleIdentifier: "com.apple.springboard")
            let appAlert = app.alerts.firstMatch
            let alert = appAlert.waitForExistence(timeout: 3) ? appAlert : spring.alerts.firstMatch
            if alert.waitForExistence(timeout: 3), let deny = alert.buttons.allElementsBoundByIndex.first(where: { $0.label.lowercased().contains("don") }) {
                XCTAssertTrue(alert.label.contains("Sweet Factory") || alert.staticTexts.allElementsBoundByIndex.contains { $0.label.contains("Sweet Factory") })
                let permissionShot = XCTAttachment(screenshot: spring.screenshot())
                permissionShot.name = "07b-notification-brand"
                permissionShot.lifetime = .keepAlways
                add(permissionShot)
                deny.tap()
                XCTAssertTrue(app.staticTexts["Reminders are disabled in Settings"].waitForExistence(timeout: 5))
                capture("07c-permission-denied")
            }
        }
        app.buttons["Done"].tap(); app.terminate(); app.launch()
        nav(app,"Recipes").tap(); XCTAssertTrue(app.staticTexts["Peach drop"].waitForExistence(timeout:5)); capture("08-restored-save")
        nav(app,"Workshop").tap(); XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval:47)
        app.activate(); app.swipeUp()
        XCTAssertTrue(app.staticTexts["While you were away"].waitForExistence(timeout:8)); capture("08b-offline-income")
        if UIDevice.current.userInterfaceIdiom == .pad { XCUIDevice.shared.orientation = .landscapeLeft; capture("09-ipad-landscape"); XCUIDevice.shared.orientation = .portrait }
    }
    func testFrenchInterface() {
        let app = XCUIApplication()
        app.launchArguments = ["-silent-qa", "-reset-onboarding-qa", "-AppleLanguages", "(fr-FR)", "-AppleLocale", "fr_FR"]
        app.launch()
        let title = app.staticTexts["onboarding-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        XCTAssertEqual(title.label, "La gelée prend forme")
        XCTAssertTrue(app.staticTexts["Sweet Factory"].exists)
        app.buttons["onboarding-skip"].tap()
        XCTAssertTrue(nav(app,"Atelier").waitForExistence(timeout:12)); capture("10-french-workshop")
        nav(app,"Recettes").tap(); capture("11-french-recipes")
    }
    func testTier1LanguageUI() {
        let app = XCUIApplication()
        let examples = [
            ("de-DE", "de_DE", "Gelee nimmt Form an", "Auftragstisch", "german"),
            ("ja-JP", "ja_JP", "ゼリーが形になる", "注文受付", "japanese"),
            ("ru-RU", "ru_RU", "Jelly takes shape", "Order desk", "fallback-en-US")
        ]
        for (language, locale, localizedTitle, orderDesk, evidence) in examples {
            app.launchArguments = ["-silent-qa", "-reset-onboarding-qa", "-AppleLanguages", "(\(language))", "-AppleLocale", locale]
            app.launch()
            let title = app.staticTexts["onboarding-title"]
            XCTAssertTrue(title.waitForExistence(timeout: 12), language)
            XCTAssertEqual(title.label, localizedTitle)
            XCTAssertTrue(app.staticTexts["Sweet Factory"].exists)
            app.buttons["onboarding-skip"].tap()
            let contracts = app.descendants(matching: .any)["open-contracts"].firstMatch
            XCTAssertTrue(contracts.waitForExistence(timeout: 8))
            contracts.tap()
            XCTAssertTrue(app.staticTexts[orderDesk].waitForExistence(timeout: 8), language)
            capture("locale-\(evidence)")
            app.terminate()
        }
    }

    func testWidgetGallery() throws {
        let app = XCUIApplication(); app.launchArguments = ["-silent-qa", "-AppleLanguages","(en-US)"]; app.launch(); XCUIDevice.shared.press(.home)
        let spring = XCUIApplication(bundleIdentifier:"com.apple.springboard")
        let icon = spring.icons["Sweet Factory"].firstMatch
        guard icon.waitForExistence(timeout:8) else { throw XCTSkip("App icon not on the current Home Screen") }
        XCTAssertEqual(icon.label, "Sweet Factory")
        let home = XCTAttachment(screenshot: spring.screenshot())
        home.name = "brand-home-screen"
        home.lifetime = .keepAlways
        add(home)
        icon.press(forDuration:1.2)
        let editHome = nav(spring, "Edit Home Screen")
        let edit = nav(spring, "Edit")
        if editHome.waitForExistence(timeout: 3), editHome.isHittable {
            editHome.tap()
        } else if !edit.exists {
            // Some SpringBoard versions put quick actions in a separate AX process.
            // Dismiss that menu and start editing with a long press on empty wallpaper.
            let frame = spring.frame
            let icons = spring.icons.allElementsBoundByIndex.map { $0.frame.insetBy(dx: -16, dy: -20) }
            let candidates = [0.78, 0.72, 0.66, 0.60, 0.84].flatMap { y in
                [0.52, 0.38, 0.66].map { x in CGVector(dx: x, dy: y) }
            }
            if let blank = candidates.first(where: { point in
                !icons.contains { $0.contains(CGPoint(x: frame.minX + point.dx * frame.width, y: frame.minY + point.dy * frame.height)) }
            }) {
                let coordinate = spring.coordinate(withNormalizedOffset: blank)
                coordinate.tap()
                coordinate.press(forDuration: 1.6)
            }
        }
        let addWidget = nav(spring, "Add Widget")
        if edit.waitForExistence(timeout: 3), edit.isHittable { edit.tap() }
        if addWidget.waitForExistence(timeout: 3), addWidget.isHittable {
            addWidget.tap()
        } else if nav(spring, "Add").isHittable {
            nav(spring, "Add").tap()
        } else if !spring.searchFields.firstMatch.exists {
            let shot = XCTAttachment(screenshot: spring.screenshot())
            shot.name = "widget-picker-system-state"
            shot.lifetime = .keepAlways
            add(shot)
            throw XCTSkip("SpringBoard did not expose a widget gallery control")
        }
        let search = spring.searchFields.firstMatch
        guard search.waitForExistence(timeout:5) else { throw XCTSkip("Widget search unavailable") }
        search.tap(); search.typeText("Sweet Factory")
        let item = spring.staticTexts["Sweet Factory"].firstMatch
        guard item.waitForExistence(timeout:8) else { throw XCTSkip("Widget indexing has not completed") }
        item.tap()
        let a = XCTAttachment(screenshot:spring.screenshot()); a.name = "12-widget-gallery"; a.lifetime = .keepAlways; self.add(a)
        spring.swipeLeft()
        let m = XCTAttachment(screenshot:spring.screenshot()); m.name = "13-widget-gallery-medium"; m.lifetime = .keepAlways; self.add(m)
    }
    #endif
}
#if os(macOS)
@main enum Mk {
    static func main() {
        let suite = Yx.defaultTestSuite
        suite.run()
        if suite.testRun?.hasSucceeded != true { exit(1) }
    }
}
#endif
