import SwiftUI
import Combine

let ink = Color(red:0.29,green:0.17,blue:0.37)
let rose = Color(red:1,green:0.48,blue:0.67)
let lilac = Color(red:0.78,green:0.49,blue:1)
let paper = Color(red:1,green:0.965,blue:0.984)

@main struct Qw7: App {
    @StateObject private var b = Bz()
    @AppStorage("jellyOnboardingCompleted") private var onboardingCompleted = false
    @State private var showFirstOrder = false
    @Environment(\.scenePhase) private var phase

    init() {
        #if DEBUG && targetEnvironment(simulator)
        if ScreenshotLaunch.current != nil { return }
        #endif
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-reset-onboarding-qa") {
            UserDefaults.standard.removeObject(forKey: "jellyOnboardingCompleted")
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            WebLaunchView { _ in
                launchContent
                .environment(\.locale, sweetFactoryLocale)
                .preferredColorScheme(.light)
                .onChange(of: phase) { _, next in
                    if next == .active { b.returning() }
                    else if next == .background { b.leaving() }
                }
            }
        }
    }

    @ViewBuilder private var launchContent: some View {
        #if DEBUG && targetEnvironment(simulator)
        if ScreenshotLaunch.current != nil {
            let workshop = Pn(b: b, showFirstOrder: $showFirstOrder)
                .transaction {
                    $0.animation = nil
                    $0.disablesAnimations = true
                }
            if let preferences = UserDefaults(suiteName: "com.sweetfactory.app.screenshot-preferences") {
                workshop.defaultAppStorage(preferences)
            } else {
                workshop
            }
        } else {
            normalContent
        }
        #else
        normalContent
        #endif
    }

    @ViewBuilder private var normalContent: some View {
        if onboardingCompleted {
            Pn(b: b, showFirstOrder: $showFirstOrder)
        } else {
            JellyOnboarding { openTicket in
                showFirstOrder = openTicket
                onboardingCompleted = true
            }
        }
    }
}

struct Pn: View {
 @Environment(\.nativeLaunchLink) private var nativeLaunchLink
    @ObservedObject var b: Bz
    @Binding var showFirstOrder: Bool
    @State var tab = 0
    @State var settings = false
    @State var help = false
    @State var selected: String? = nil
    @State var filter = 0
    #if DEBUG && targetEnvironment(simulator)
    private enum WorkshopDestination: Hashable { case orderDesk, firstContract }
    @State private var workshopPath: [WorkshopDestination] = []

    init(b: Bz, showFirstOrder: Binding<Bool>) {
        self.b = b
        _showFirstOrder = showFirstOrder
        if let capture = ScreenshotLaunch.current {
            _tab = State(initialValue: capture.tab)
            _filter = State(initialValue: capture == .packingQueue ? 2 : 0)
            switch capture {
            case .orderDesk:
                _workshopPath = State(initialValue: [.orderDesk])
            case .productionFloor, .comparison:
                _workshopPath = State(initialValue: [.orderDesk, .firstContract])
            default:
                break
            }
        }
    }
    #endif
    @Environment(\.horizontalSizeClass) var size
    private let clock = Timer.publish(every:1,on:.main,in:.common).autoconnect()
    var columns: [GridItem] { [.init(.adaptive(minimum:size == .regular ? 300 : 270),spacing:16)] }
    var body: some View {
        TabView(selection:$tab) {
            page(sweetFactoryName,subtitle:"A little sweetness, always growing", isWorkshop: true) { workshop }.tabItem { Label(lx("Workshop"),systemImage:"building.2.fill") }.tag(0)
            page("Upgrades",subtitle:"Build your sweetest production line") { upgrades }.tabItem { Label(lx("Upgrades"),systemImage:"point.3.connected.trianglepath.dotted") }.tag(1)
            page("Orders",subtitle:"Made with care. Delivered with a smile.") { orders }.tabItem { Label(lx("Orders"),systemImage:"shippingbox.fill") }.tag(2)
            page("Recipe chest",subtitle:"Merge two sweets. Discover something new.") { recipes }.tabItem { Label(lx("Recipes"),systemImage:"book.closed.fill") }.tag(3)
        }.tint(ink).onReceive(clock) { _ in b.tick() }
        .onChange(of: nativeLaunchLink, initial: true) { _, event in if event?.url.host == "orders" { tab = 2 } }
        .fullScreenCover(isPresented: $showFirstOrder) {
            NavigationStack {
                JellyContractRoom(store: b, contract: JellyContract.campaign[0][0])
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { showFirstOrder = false } } }
            }
        }
        .sheet(isPresented:$settings) { preferences }
        .sheet(isPresented:$help) { guide }
        .sheet(item:Binding(get:{ selected.map{ Nw(id:$0) } },set:{ selected = $0?.id })) { choice in
            NavigationStack { List(Rk.all.filter{b.v.seen.contains($0.id)}) { r in Button { b.perform { s,n in s.assign(choice.id,r.id,n); return true }; selected = nil } label: { HStack { Text(r.glyph).font(.title); Text(lx(r.title)); Spacer(); Text(lx("Make")) } }.foregroundStyle(ink) }.navigationTitle(lx("Choose a recipe")).toolbar { Button(lx("Close")) { selected = nil } } }.presentationDetents([.medium,.large])
        }
        .alert(lx("Save notice"),isPresented:Binding(get:{b.message != nil},set:{if !$0 { b.message = nil }})) { Button(lx("OK")) { b.message = nil } } message: { Text(lx(b.message ?? "")) }
        .sheet(isPresented:Binding(get:{b.conflict != nil && !settings && !help && selected == nil},set:{_ in})) { conflictView.interactiveDismissDisabled() }
    }
    @ViewBuilder func page<V: View>(_ title: String, subtitle: String, isWorkshop: Bool = false, @ViewBuilder content: () -> V) -> some View {
        let root = ScrollView {
            VStack(alignment:.leading,spacing:22) {
                HStack(alignment:.top) {
                    VStack(alignment:.leading,spacing:6) { Text(lx(title)).font(.system(.largeTitle,design:.rounded,weight:.heavy)); Text(lx(subtitle)).font(.subheadline).foregroundStyle(ink.opacity(0.75)) }
                    Spacer(minLength:12)
                    Button { settings = true } label: { Image(systemName:"slider.horizontal.3").font(.title3).padding(13).background(.white,in:Circle()) }.accessibilityLabel(lx("Settings"))
                }
                if b.now < b.v.last { Label(lx("Device time is earlier than your save. Progress resumes when the clock catches up."),systemImage:"clock.badge.exclamationmark").font(.subheadline).padding(16).background(.white,in:RoundedRectangle(cornerRadius:18)) }
                content().disabled(b.now < b.v.last)
            }.padding(size == .regular ? 32 : 20).frame(maxWidth:1100).frame(maxWidth:.infinity)
        }.background(paper).foregroundStyle(ink)
        #if DEBUG && targetEnvironment(simulator)
        if isWorkshop, let capture = ScreenshotLaunch.current {
            NavigationStack(path: $workshopPath) {
                root.navigationDestination(for: WorkshopDestination.self) { destination in
                    switch destination {
                    case .orderDesk:
                        JellyContractCatalog(store: b)
                    case .firstContract:
                        JellyContractRoom(store: b, contract: JellyContract.campaign[0][0], capture: capture)
                    }
                }
            }
        } else {
            NavigationStack { root }
        }
        #else
        NavigationStack { root }
        #endif
    }
    var workshop: some View {
        VStack(alignment:.leading,spacing:20) {
            NavigationLink {
                JellyContractCatalog(store: b)
            } label: {
                HStack(spacing: 12) {
                    JellySample(fruit: .berry).frame(width: 42).rotationEffect(.degrees(-11))
                    JellySample(fruit: .citrus).frame(width: 32).rotationEffect(.degrees(9))
                    Text("Jelly contracts").font(.system(.headline, design: .serif).weight(.black))
                    Spacer(minLength: 4)
                    Image(systemName: "arrow.right")
                }
                .padding(14)
                .foregroundStyle(JellyPalette.cream)
                .background(JellyPalette.ink, in: RoundedRectangle(cornerRadius: 10))
            }
            .accessibilityIdentifier("open-contracts")
            HStack(spacing:12) { stat("Factory coins",value:nm(b.v.coins),icon:"circle.fill",color:rose); stat("Coins / minute",value:nm(b.v.rate*60),icon:"leaf.fill",color:lilac) }
            VStack(alignment:.leading,spacing:14) {
                HStack { Label(lx("THE CANDY FLOOR"),systemImage:"sparkle").font(.caption.weight(.bold)).tracking(1.5); Spacer(); Text(lx("Running")).font(.caption.bold()).padding(.horizontal,10).padding(.vertical,6).background(.white.opacity(0.7),in:Capsule()) }
                Xd(v:b.v).frame(height:size == .regular ? 280 : 210).accessibilityElement(children:.ignore).accessibilityLabel(lx("Your candy conveyor is running"))
                HStack { VStack(alignment:.leading,spacing:4) { Text(lx("Good things take a little time.")).font(.headline); Text(lx("Your factory keeps working while you’re away.")).font(.caption) }; Spacer() }
            }.padding(20).background(LinearGradient(colors:[Color(red:1,green:0.84,blue:0.92),Color(red:0.9,green:0.8,blue:1)],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:28))
            if b.v.away >= 1 { HStack { Image(systemName:"moon.stars.fill").font(.title2).foregroundStyle(lilac); VStack(alignment:.leading) { Text(lx("While you were away")).font(.headline); Text(localizedFormat("%@ coins", "+" + nm(b.v.away))).font(.subheadline) }; Spacer(); Button(lx("Lovely!")) { b.v.away = 0; b.persist() }.buttonStyle(Kd()) }.padding(18).background(.white,in:RoundedRectangle(cornerRadius:22)) }
            HStack { Text(lx("Production lines")).font(.title2.bold()); Spacer(); Button { help = true } label: { Image(systemName:"questionmark.circle").font(.title3) }.accessibilityLabel(lx("How to play")) }
            LazyVGrid(columns:columns,spacing:16) { ForEach(Array(b.v.lines.enumerated()),id:\.element.id) { index,line in lineCard(index,line) } }
            HStack { Text(lx("On the shelf")).font(.title2.bold()); Spacer(); Button(lx("Merge sweets")) { tab = 3 }.font(.subheadline.bold()) }
            LazyVGrid(columns:[.init(.adaptive(minimum:85))],spacing:10) { ForEach(Rk.all.filter{b.v.seen.contains($0.id)}) { r in VStack(spacing:6) { Text(r.glyph).font(.system(size:32)); Text(nm(Double(b.v.stock[r.id]))).font(.headline); Text(lx(r.title)).font(.caption2).multilineTextAlignment(.center) }.frame(maxWidth:.infinity,minHeight:100).padding(8).background(.white,in:RoundedRectangle(cornerRadius:20)) } }
            eventCard
            Text(lx("Factory coins stay in this game and are used for upgrades and decorations.")).font(.caption).foregroundStyle(ink.opacity(0.75))
        }
    }
    func stat(_ title: String,value: String,icon: String,color: Color) -> some View {
        VStack(alignment:.leading,spacing:8) { HStack { Image(systemName:icon).foregroundStyle(color); Text(lx(title)).font(.caption.weight(.semibold)) }; Text(value).font(.system(.title,design:.rounded,weight:.heavy)).minimumScaleFactor(0.6).lineLimit(1) }.frame(maxWidth:.infinity,alignment:.leading).padding(16).background(.white,in:RoundedRectangle(cornerRadius:22))
    }
    func lineCard(_ index: Int,_ l: Zq) -> some View {
        let r = Rk.all[l.r]
        let progress = min(0.999,max(0,(b.now-l.t)/b.v.cycle(l.r)))
        return VStack(alignment:.leading,spacing:12) {
            HStack { Text(r.glyph).font(.system(size:37)); VStack(alignment:.leading,spacing:4) { Text("Line \(index + 1)").font(.caption.bold()).foregroundStyle(ink.opacity(0.75)); Text(lx(r.title)).font(.headline) }; Spacer(); Image(systemName:"gearshape.2.fill").foregroundStyle(lilac) }
            HStack { Text(lx(progress < 0.33 ? "Mixing" : progress < 0.7 ? "Baking" : "Cooling")).font(.caption.weight(.semibold)); Spacer(); Text(Measurement(value: ceil(b.v.cycle(l.r) * (1 - progress)), unit: UnitDuration.seconds), format: .measurement(width: .abbreviated, usage: .asProvided)).monospacedDigit().font(.caption) }
            ProgressView(value:progress).tint(rose)
            Button { selected = l.id } label: { HStack { Text(lx("Change recipe")); Spacer(); Image(systemName:"arrow.triangle.2.circlepath") } }.font(.subheadline.bold()).padding(.top,4)
        }.padding(18).background(.white,in:RoundedRectangle(cornerRadius:24))
    }
    var upgrades: some View {
        VStack(alignment:.leading,spacing:20) {
            stat("Factory coins",value:nm(b.v.coins),icon:"circle.fill",color:rose)
            Text(lx("A small idea. A sweeter factory.")).font(.title2.bold())
            LazyVGrid(columns:columns,spacing:18) {
                upgradeCard(0,"Whisk & wonder","Faster cycles on every line",icon:"fan.fill",level:b.v.speed,maxLevel:8,cost:b.v.speedCost)
                upgradeCard(1,"Room to grow","Add another independent conveyor",icon:"building.2.fill",level:b.v.lines.count,maxLevel:4,cost:b.v.lineCost)
                upgradeCard(2,"Pack with care","Shorter packing times for new orders",icon:"shippingbox.fill",level:b.v.packing,maxLevel:5,cost:b.v.packCost)
            }
            Label(lx("Discover recipes by merging two matching sweets in the recipe chest."),systemImage:"arrow.triangle.merge").font(.subheadline).padding(18).background(Color.white,in:RoundedRectangle(cornerRadius:22))
            Text(lx("Dress your workshop")).font(.title2.bold())
            LazyVGrid(columns:columns,spacing:16) { ForEach(0..<3) { k in
                HStack(spacing:14) { RoundedRectangle(cornerRadius:12).fill(k == 0 ? rose : k == 1 ? lilac : Color.mint).frame(width:48,height:48).overlay(Image(systemName:"paintpalette.fill").foregroundStyle(.white)); VStack(alignment:.leading,spacing:6) { Text(lx(["Rose studio","Lilac studio","Mint studio"][k])).font(.headline); Text(b.v.skins.contains(k) ? lx("Owned") : localizedFormat("%@ coins", nm(300))).font(.caption) }; Spacer(); Button(b.v.skin == k ? lx("Selected") : lx("Choose")) { b.perform { $0.decoration(k,$1) } }.buttonStyle(Kd()).disabled(b.v.skin == k || (!b.v.skins.contains(k) && b.v.coins < 300)) }.padding(16).background(.white,in:RoundedRectangle(cornerRadius:22))
            } }
        }
    }
    func upgradeCard(_ k: Int,_ title: String,_ detail: String,icon: String,level: Int,maxLevel: Int,cost: Int) -> some View {
        VStack(alignment:.leading,spacing:15) { HStack { Image(systemName:icon).font(.largeTitle).foregroundStyle(k == 1 ? rose : lilac); Spacer(); Text("Level \(level)/\(maxLevel)").font(.caption.bold()).padding(8).background(paper,in:Capsule()) }; Text(lx(title)).font(.title3.bold()); Text(lx(detail)).font(.subheadline).foregroundStyle(ink.opacity(0.7)); HStack(spacing:5) { ForEach(0..<maxLevel,id:\.self) { i in Capsule().fill(i < level ? rose : paper).frame(height:6) } }; Button { b.perform{$0.buy(k,$1)} } label: { Text(level >= maxLevel ? lx("Fully upgraded") : localizedFormat("Upgrade · %@", localizedFormat("%@ coins", nm(Double(cost))))).frame(maxWidth:.infinity) }.buttonStyle(Kd()).disabled(level >= maxLevel || b.v.coins < Double(cost)) }.padding(20).background(.white,in:RoundedRectangle(cornerRadius:26))
    }
    var orders: some View {
        VStack(alignment:.leading,spacing:18) {
            HStack(spacing:12) { stat("Delivered",value:nm(Double(b.v.shipped)),icon:"checkmark.seal.fill",color:lilac); stat("Ready",value:nm(Double(b.v.orders.filter{$0.status == 2}.count)),icon:"shippingbox.fill",color:rose) }
            Picker(lx("Order type"),selection:$filter) { Text(lx("All shops")).tag(0); Text(lx("Daily orders")).tag(1); Text(lx("Packing queue")).tag(2) }.pickerStyle(.segmented)
            Text(lx("Pack sweets from your shelf. Deliver each parcel before its deadline.")).font(.subheadline).foregroundStyle(ink.opacity(0.7))
            let list = b.v.orders.filter { filter == 0 ? $0.status < 4 : filter == 1 ? $0.daily : ($0.status == 1 || $0.status == 2) }.sorted{$0.status == $1.status ? $0.limit < $1.limit : $0.status > $1.status}
            if list.isEmpty { empty("The conveyor is quiet","Pack an order from All shops to start your queue.","shippingbox") }
            LazyVGrid(columns:columns,spacing:16) { ForEach(list) { o in orderCard(o) } }
            Text(lx("Daily orders refresh at midnight UTC. Expired parcels return their sweets to your shelf.")).font(.caption).foregroundStyle(ink.opacity(0.75))
        }
    }
    func orderCard(_ o: Jp) -> some View {
        let r = Rk.all[o.r]
        return VStack(alignment:.leading,spacing:14) {
            HStack { Image(systemName:"storefront.fill").foregroundStyle(lilac); Text(lx(["Corner café","Little market","Garden bakery","Cloud shop"][o.shop])).font(.headline); Spacer(); if o.daily { Image(systemName:"sun.max.fill").foregroundStyle(rose).accessibilityLabel(lx("Daily order")) } }
            HStack(spacing:14) { Text(r.glyph).font(.system(size:42)); VStack(alignment:.leading,spacing:5) { Text(lx(r.title)).font(.headline); Text("Sweets: \(o.q) · Coins: \(o.pay)").font(.subheadline) }; Spacer() }
            if o.status == 1, let start = o.began, let end = o.end {
                if start > b.now { Text(lx("Queued")).font(.subheadline.bold()) } else { Text(lx("Packing")).font(.subheadline.bold()) }
                packingProgress(start: start, end: end)
            } else if o.status == 2 { Button(lx("Deliver order")) { b.perform{$0.deliver(o.id,$1)} }.buttonStyle(Kd()).accessibilityIdentifier("deliverOrder") }
            else if o.status >= 3 { Label(lx(o.status == 3 ? "Delivered" : "Deadline passed"),systemImage:o.status == 3 ? "checkmark.circle.fill" : "clock").font(.subheadline.bold()) }
            else { HStack { Text("On shelf: \(b.v.stock[o.r])/\(o.q)").font(.caption); Spacer(); Button(lx("Pack order")) { b.perform{$0.pack(o.id,$1)} }.buttonStyle(Kd()).disabled(b.v.stock[o.r] < o.q || b.v.e8(o,Date().timeIntervalSince1970) >= o.limit).accessibilityIdentifier("packOrder") }; if b.v.e8(o,Date().timeIntervalSince1970) >= o.limit { Text(lx("The packing queue cannot meet this deadline.")).font(.caption) } }
            if o.status < 3 { HStack { Image(systemName:"clock"); Text(lx("Deadline")); Text(Date(timeIntervalSince1970:o.limit),style:.relative).monospacedDigit() }.font(.caption).foregroundStyle(ink.opacity(0.75)) }
        }.padding(20).background(.white,in:RoundedRectangle(cornerRadius:25))
    }

    @ViewBuilder private func packingProgress(start: Double, end: Double) -> some View {
        #if DEBUG && targetEnvironment(simulator)
        if let time = b.screenshotTime {
            ProgressView(value: max(0, min(time - start, end - start)), total: end - start)
                .tint(rose)
                .labelsHidden()
            HStack {
                Text(lx("Ready in"))
                Text(Duration.seconds(max(0, end - time)).formatted(.time(pattern: .minuteSecond)))
                    .monospacedDigit()
            }.font(.caption)
        } else {
            livePackingProgress(start: start, end: end)
        }
        #else
        livePackingProgress(start: start, end: end)
        #endif
    }

    private func livePackingProgress(start: Double, end: Double) -> some View {
        Group {
            ProgressView(timerInterval:Date(timeIntervalSince1970:start)...Date(timeIntervalSince1970:end),countsDown:false).tint(rose).labelsHidden()
            HStack { Text(lx("Ready in")); Text(Date(timeIntervalSince1970:end),style:.timer).monospacedDigit() }.font(.caption)
        }
    }
    var recipes: some View {
        VStack(alignment:.leading,spacing:20) {
            HStack { Text("\(b.v.seen.count) / 8").font(.system(.largeTitle,design:.rounded,weight:.heavy)); VStack(alignment:.leading) { Text(lx("Recipes discovered")).font(.headline); Text(lx("Two of a kind make the next sweet.")).font(.caption) }; Spacer(); Image(systemName:"sparkles").font(.largeTitle).foregroundStyle(lilac) }.padding(20).background(Color.white,in:RoundedRectangle(cornerRadius:25))
            LazyVGrid(columns:columns,spacing:18) { ForEach(Rk.all) { r in
                let unlocked = b.v.seen.contains(r.id)
                VStack(alignment:.leading,spacing:14) { HStack { Text(unlocked ? r.glyph : "✧").font(.system(size:54)).frame(width:74,height:74).background(paper,in:RoundedRectangle(cornerRadius:22)); Spacer(); Image(systemName:unlocked ? "checkmark.seal.fill" : "lock.fill").foregroundStyle(unlocked ? lilac : ink.opacity(0.25)) }; Text(unlocked ? lx(r.title) : lx("A sweet discovery awaits")).font(.title3.bold()); if unlocked { HStack { Text("On shelf: \(b.v.stock[r.id])"); Spacer(); Text("\(Int(r.worth)) coins per cycle") }.font(.caption); if r.id < 7 { Button { b.perform{$0.merge(r.id,$1)} } label: { HStack { Text(lx("Merge 2")); Spacer(); Text("→ "+Rk.all[r.id+1].glyph) }.frame(maxWidth:.infinity) }.buttonStyle(Kd()).disabled(b.v.stock[r.id] < 2).accessibilityIdentifier("merge-\(r.id)") } else { Text(lx("Your collection is complete!")).font(.headline).foregroundStyle(lilac) } } else { Text(lx("Merge the previous recipe to unlock this conveyor recipe.")).font(.subheadline).foregroundStyle(ink.opacity(0.75)) } }.padding(20).frame(maxWidth:.infinity,alignment:.leading).background(.white,in:RoundedRectangle(cornerRadius:26))
            } }
        }
    }
    var eventCard: some View {
        let active = Vv.calendar(Date().timeIntervalSince1970).2 <= 7
        return VStack(alignment:.leading,spacing:12) {
            HStack { Image(systemName:"calendar.badge.clock").foregroundStyle(lilac); Text(lx("Sweet Week")).font(.title3.bold()); Spacer(); Text(lx(active ? "Now open" : "Next month")).font(.caption.bold()) }
            Text(lx("A fresh collection challenge on days 1–7 of each month (UTC).")).font(.subheadline)
            if active { Text(lx("Make 120 sweets")+" · \(min(120,b.v.eventMade))/120").font(.caption); ProgressView(value:Double(min(120,b.v.eventMade)),total:120).tint(rose); Text(lx("Deliver 3 orders")+" · \(min(3,b.v.eventShipped))/3").font(.caption); Button(lx(b.v.eventClaimed ? "Challenge completed" : "Collect 500 coins")) { b.perform{$0.claim($1)} }.buttonStyle(Kd()).disabled(b.v.eventClaimed || b.v.eventMade < 120 || b.v.eventShipped < 3) }
            else { HStack { Text(lx("Begins")); Text(Vv.eventStart(Date().timeIntervalSince1970),style:.date) }.font(.headline) }
        }.padding(20).background(lilac.opacity(0.12),in:RoundedRectangle(cornerRadius:24))
    }
    func empty(_ title: String,_ text: String,_ icon: String) -> some View { VStack(spacing:12) { Image(systemName:icon).font(.largeTitle).foregroundStyle(lilac); Text(lx(title)).font(.headline); Text(lx(text)).font(.subheadline).multilineTextAlignment(.center) }.frame(maxWidth:.infinity).padding(30).background(.white,in:RoundedRectangle(cornerRadius:24)) }
    @AppStorage("workshopSoundEnabled") private var workshopSound = true
    @AppStorage("workshopMusicEnabled") private var workshopMusic = false
    var preferences: some View {
        NavigationStack { Form {
            Section("Sound") {
                Toggle("Sound effects", isOn: $workshopSound)
                Toggle("Workshop music", isOn: $workshopMusic)
            }
            Section(lx("Reminders")) { Text(lx("Get a gentle reminder when a parcel is ready and when Sweet Week begins.")).font(.subheadline); Toggle(lx("Local reminders"),isOn:Binding(get:{b.v.notices},set:{on in Task { await b.reminders(on) }})); Text(lx(b.noticeState)).font(.caption); if b.noticeState == "Reminders are disabled in Settings" { Button(lx("Open Settings")) { if let url = URL(string:UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } } } }
            if b.conflict != nil { Section(lx("Choose your factory")) { m8 } }
   Fe56cd(encode: b.preparee56cd, apply: b.accepte56cd)
            Section(lx("About your factory")) { Text(lx("Fully offline. No ads, purchases, accounts or tracking. Choose a file to open, or send a copy directly to someone. Changes stay on this device until you share again.")); Text(lx("Production uses your device clock. Moving the clock backward pauses progress until time catches up.")); Button(lx("How to play")) { settings = false; DispatchQueue.main.asyncAfter(deadline:.now()+0.4) { help = true } }; Text(verbatim: "\(sweetFactoryName) · 1.2.3 (17)").font(.caption) }
        }.navigationTitle(lx("Settings")).toolbar { Button(lx("Done")) { settings = false } } }
    }
    var guide: some View {
        NavigationStack { ScrollView { VStack(alignment:.leading,spacing:24) {
            Text(lx("Your first little factory")).font(.largeTitle.bold())
            guideRow("1","Bake while you’re away","Every line mixes, bakes and cools sweets automatically. Coins grow by the production rate and elapsed device time.")
            guideRow("2","Merge to discover","Use two matching sweets to make one of the next recipe. A discovered recipe can be assigned to any line.")
            guideRow("3","Pack, then deliver","Orders use sweets from your shelf. One packing queue serves every shop. Return before the deadline to deliver ready parcels and collect coins.")
            guideRow("4","Grow at your pace","Spend factory coins on faster tools, extra lines and decorations. All features are free and work offline.")
        }.padding(24).foregroundStyle(ink) }.background(paper).toolbar { Button(lx("Done")) { help = false } } }
    }
    func guideRow(_ number: String,_ title: String,_ detail: String) -> some View { HStack(alignment:.top,spacing:16) { Text(number).font(.title2.bold()).padding(14).background(rose.opacity(0.2),in:Circle()); VStack(alignment:.leading,spacing:8) { Text(lx(title)).font(.title3.bold()); Text(lx(detail)).font(.body) } } }
    var m8: some View {
        VStack(alignment:.leading,spacing:18) {
            Text(lx("Review the imported save before replacing the one on this device. Coins and stock stay separate."))
            if let c = b.conflict {
                Text(lx("This device") + ": " + localizedFormat("%@ coins", nm(b.v.coins)) + " · " + localizedFormat("Delivered: %lld", b.v.shipped))
                Text(lx("Imported save") + ": " + localizedFormat("%@ coins", nm(c.coins)) + " · " + localizedFormat("Delivered: %lld", c.shipped))
                Text(lx(b.sync)).font(.caption)
                Button(lx("Keep this device")) { Task { await b.resolve(false) } }.buttonStyle(Kd()).disabled(b.busy)
                Button(lx("Use imported save")) { Task { await b.resolve(true) } }.buttonStyle(Kd()).disabled(b.busy)
                Button(lx("Continue offline")) { b.h9() }.buttonStyle(Kd())
            }
        }
    }
    var conflictView: some View {
        NavigationStack { VStack(alignment:.leading,spacing:24) { Text(lx("Choose your factory")).font(.largeTitle.bold()); m8; Spacer() }.padding(24).foregroundStyle(ink).background(paper) }
    }
}
struct Nw: Identifiable { var id: String }
struct Kd: ButtonStyle {
    @Environment(\.isEnabled) var enabled
    func makeBody(configuration:Configuration) -> some View { configuration.label.font(.subheadline.bold()).padding(.horizontal,16).padding(.vertical,12).foregroundStyle(enabled ? Color.white : ink.opacity(0.4)).background(enabled ? ink : ink.opacity(0.08),in:RoundedRectangle(cornerRadius:14)).scaleEffect(configuration.isPressed ? 0.97 : 1) }
}
struct Xd: View {
    var v: Vv
    var accent: Color { v.skin == 0 ? rose : v.skin == 1 ? lilac : .mint }
    var body: some View {
        GeometryReader { g in ZStack {
            Ellipse().fill(ink.opacity(0.07)).frame(width:g.size.width*0.95,height:40).position(x:g.size.width/2,y:g.size.height*0.88)
            HStack(alignment:.bottom,spacing:7) {
                VStack(spacing:0) { RoundedRectangle(cornerRadius:8).fill(.white.opacity(0.8)).frame(width:25,height:38).overlay(Image(systemName:"sparkle").foregroundStyle(accent)); RoundedRectangle(cornerRadius:14).fill(accent).frame(width:90,height:100).overlay(VStack { Image(systemName:"heart.fill").font(.title).foregroundStyle(.white); HStack(spacing:5) { ForEach(0..<3) { _ in Circle().fill(ink.opacity(0.25)).frame(width:9,height:9) } } }) }
                VStack(spacing:0) { HStack(spacing:6) { ForEach(0..<3) { i in Text(Rk.all[v.lines[i % v.lines.count].r].glyph).font(.system(size:g.size.width > 500 ? 50 : 32)).rotationEffect(.degrees(i == 1 ? -12 : 9)) } }.padding(.bottom,8); RoundedRectangle(cornerRadius:12).fill(ink.opacity(0.8)).frame(height:30).overlay(HStack(spacing:14) { ForEach(0..<7) { _ in Capsule().fill(.white.opacity(0.4)).frame(width:8,height:17) } }); HStack { RoundedRectangle(cornerRadius:4).fill(lilac).frame(width:15,height:25); Spacer(); RoundedRectangle(cornerRadius:4).fill(lilac).frame(width:15,height:25) }.padding(.horizontal,18) }.frame(maxWidth:250)
                VStack(spacing:3) { Image(systemName:"shippingbox.fill").font(.system(size:43)).foregroundStyle(accent); RoundedRectangle(cornerRadius:5).fill(.white.opacity(0.6)).frame(width:53,height:14) }
            }.padding(.horizontal,8).frame(maxWidth:.infinity).position(x:g.size.width/2,y:g.size.height*0.53)
            Image(systemName:"sparkle").font(.title).foregroundStyle(.white).position(x:g.size.width*0.82,y:25)
            Image(systemName:"sparkle").font(.caption).foregroundStyle(.white).position(x:g.size.width*0.46,y:15)
        } }
    }
}

import UniformTypeIdentifiers

private struct Fe56cd:View {
 let encode:() throws -> Data
 let apply:(Data) throws -> Void
 @State private var exporting=false
 @State private var importing=false
 @State private var document:Envelope?
 @State private var status=""
 private struct Envelope:FileDocument {
  static var readableContentTypes:[UTType]{[.json]}
  let contents:Data
  init(contents:Data){self.contents=contents}
  init(configuration:ReadConfiguration)throws{guard let data=configuration.file.regularFileContents else{throw CocoaError(.fileReadCorruptFile)};contents=data}
  func fileWrapper(configuration:WriteConfiguration)throws->FileWrapper{FileWrapper(regularFileWithContents:contents)}
 }
 var body:some View {
  VStack(alignment:.leading,spacing:12){
   Button {do {let payload=try encode();let obj=try JSONSerialization.jsonObject(with:payload,options:[.fragmentsAllowed])
    document=Envelope(contents:try JSONSerialization.data(withJSONObject:["format":"com.sweetfactory.app/1","payload":obj]));status="";exporting=true
   }catch{status=lx("The file could not be exported.")}} label:{Label("Export file",systemImage:"square.and.arrow.up")}.buttonStyle(.borderless)
   Button {importing=true} label:{Label("Import file",systemImage:"square.and.arrow.down")}.buttonStyle(.borderless)
   if !status.isEmpty {
       Text(status).font(.footnote).foregroundStyle(.secondary)
           .accessibilityIdentifier("file-transfer-status")
   }
  }.fileExporter(isPresented:$exporting,document:document,contentType:.json,defaultFilename:"\(sweetFactoryName) - \(lx("Records"))"){
   switch $0 {
   case .success: status = lx("File exported")
   case .failure: status = lx("The file could not be exported.")
   }
  }.fileImporter(isPresented:$importing,allowedContentTypes:[.json]){
   do {let url=try $0.get();let scoped=url.startAccessingSecurityScopedResource();defer{if scoped{url.stopAccessingSecurityScopedResource()}}
    guard let size=try url.resourceValues(forKeys:[.fileSizeKey]).fileSize,size>0,size<100_000_000 else{throw CocoaError(.fileReadTooLarge)}
    let raw=try JSONSerialization.jsonObject(with:Data(contentsOf:url))
    guard let envelope=raw as? [String:Any],envelope["format"] as? String=="com.sweetfactory.app/1",let payload=envelope["payload"] else{throw CocoaError(.fileReadCorruptFile)}
    try apply(JSONSerialization.data(withJSONObject:payload,options:[.fragmentsAllowed]));status=lx("File imported")
   }catch CocoaError.userCancelled { } catch { status=lx("The file could not be imported.") }
  }
 }
}
