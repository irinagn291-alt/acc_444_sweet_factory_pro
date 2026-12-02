import SwiftUI
import WidgetKit
import UserNotifications

@MainActor final class Bz: ObservableObject {
    @Published var v: Vv
    @Published var message: String? = nil
    @Published var sync = "Stored on this device"
    @Published var conflict: Vv? = nil
    @Published var busy = false
    @Published var noticeState = "Reminders are off"
    
    private var epoch = 0
    private var p8 = true
    private var planner: Task<Void,Never>?
    private var syncedEdit: Double { get { UserDefaults.standard.double(forKey:"cloudEdit") } set { UserDefaults.standard.set(newValue,forKey:"cloudEdit") } }
    private let file: URL?
    private var lastWrite = Date.distantPast
    #if DEBUG && targetEnvironment(simulator)
    private(set) var screenshotTime: Double?
    #endif
    var now: Double {
        #if DEBUG && targetEnvironment(simulator)
        if let screenshotTime { return screenshotTime }
        #endif
        return Date().timeIntervalSince1970
    }

    init() {
        #if DEBUG && targetEnvironment(simulator)
        if let capture = ScreenshotLaunch.current {
            let time = Date().timeIntervalSince1970
            screenshotTime = time
            file = nil
            v = capture.ledger(at: time)
            return
        }
        #endif
        let root = FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("PetalLedger",isDirectory:true)
        try? FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
        let file = root.appendingPathComponent("factory.json")
        self.file = file
        var recovered = false
        if let data = try? Data(contentsOf:file), let s = try? JSONDecoder().decode(Vv.self,from:data), s.valid { v = s }
        else if let data = try? Data(contentsOf:file.appendingPathExtension("backup")), let s = try? JSONDecoder().decode(Vv.self,from:data), s.valid { v = s; recovered = true }
        else { v = Vv(); recovered = FileManager.default.fileExists(atPath:file.path) }
        let elapsed = Date().timeIntervalSince1970-v.last
        let earned = v.advance(Date().timeIntervalSince1970)
        if elapsed > 45 { v.away += earned }
        if recovered { message = "The last save could not be read. A backup was restored when available." }
        persist()
        Task { await permissionStatus(); plan(); if v.cloud { await cloudSync() } }
    }
    private func z3(_ n: Double) { let gap = n-v.last; let earned = v.advance(n); if gap > 45 { v.away += earned } }
    func tick() {
        #if DEBUG && targetEnvironment(simulator)
        guard screenshotTime == nil else { return }
        #endif
        guard p8 else { return }; z3(now); if Date().timeIntervalSince(lastWrite) > 15 { persist() }
    }
    func perform(_ action: (inout Vv, Double) -> Bool) {
        let now = self.now; z3(now)
        if action(&v,now) { persist(); plan() }
    }
    func persist() {
        guard let file else { return }
        do {
            let data = try JSONEncoder().encode(v)
            if let old = try? Data(contentsOf:file), let saved = try? JSONDecoder().decode(Vv.self,from:old), saved.valid { try old.write(to:file.appendingPathExtension("backup"),options:.atomic) }
            try data.write(to:file,options:.atomic)
            lastWrite = Date()
            if let shared = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier:sfGroup) { try data.write(to:shared.appendingPathComponent("factory.json"),options:.atomic) }
            WidgetCenter.shared.reloadAllTimelines()
        } catch { message = "The save could not be written. Free device storage and try again." }
    }
    func leaving() { tick(); p8 = false; persist(); plan(); if v.cloud { Task { await cloudSync() } } }
    func returning() {
        #if DEBUG && targetEnvironment(simulator)
        guard screenshotTime == nil else { return }
        #endif
        p8 = true; z3(now); persist()
        Task { await permissionStatus(); plan(); if v.cloud { await cloudSync() } }
    }
    func permissionStatus() async {
        #if DEBUG && targetEnvironment(simulator)
        guard screenshotTime == nil else { return }
        #endif
        let s = await UNUserNotificationCenter.current().notificationSettings()
        noticeState = s.authorizationStatus == .authorized ? "Reminders are on" : s.authorizationStatus == .denied ? "Reminders are disabled in Settings" : "Reminders are off"
    }
    func reminders(_ on: Bool) async {
        #if DEBUG && targetEnvironment(simulator)
        guard screenshotTime == nil else { return }
        #endif
        if on {
            do { v.notices = try await UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound,.badge]) }
            catch { v.notices = false }
        } else { v.notices = false }
        await permissionStatus(); persist(); plan()
    }
    func plan() {
        #if DEBUG && targetEnvironment(simulator)
        guard screenshotTime == nil else { return }
        #endif
        #if DEBUG
        // QA suppresses notification scheduling as well as workshop audio.
        guard !ProcessInfo.processInfo.arguments.contains("-silent-qa") else { return }
        #endif
        planner?.cancel()
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard v.notices else { return }
        let snapshot = v
        planner = Task {
        let settings = await center.notificationSettings()
        guard !Task.isCancelled, settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else { return }
        for o in snapshot.orders where o.status == 1 {
            guard !Task.isCancelled else { return }
            guard let end = o.end, end > Date().timeIntervalSince1970, end < o.limit else { continue }
            let c = UNMutableNotificationContent(); c.title = lx("An order is ready"); c.body = lx("Your sweets are packed. Open the factory to deliver them before the deadline."); c.sound = .default
            do { try await center.add(.init(identifier:o.id,content:c,trigger:UNTimeIntervalNotificationTrigger(timeInterval:max(1,end-Date().timeIntervalSince1970),repeats:false))) } catch { noticeState = "Reminders could not be scheduled. Try again." }
        }
        let c = UNMutableNotificationContent(); c.title = lx("A new Sweet Week begins"); c.body = lx("Visit your factory for this month’s collection challenge."); c.sound = .default
        let d = Calendar.current.dateComponents([.year,.month,.day,.hour],from:Vv.eventStart(Date().timeIntervalSince1970).addingTimeInterval(9*3600))
        guard !Task.isCancelled else { return }
        do { try await center.add(.init(identifier:"season",content:c,trigger:UNCalendarNotificationTrigger(dateMatching:d,repeats:false))) } catch { noticeState = "Reminders could not be scheduled. Try again." }
        }
    }
    func cloudSync() async {}
 func preparee56cd() throws -> Data {
  let value: Vv = v
  return try JSONEncoder().encode(value)
 }
 func accepte56cd(_ data:Data) throws {
  let incoming = try JSONDecoder().decode(Vv.self, from:data)
  guard incoming.valid else{throw CocoaError(.fileReadCorruptFile)};conflict=incoming
 }

    func resolve(_ useCloud: Bool) async { if useCloud,let other=conflict,other.valid {v=other;v.cloud=false;z3(now);persist()};conflict=nil }
    func h9() { epoch += 1; v.cloud = false; conflict = nil;  sync = "Stored on this device"; persist() }
    func t8(_ on: Bool) { if !on { h9(); return }; epoch += 1; v.cloud = true; persist(); Task { await cloudSync() } }
}
