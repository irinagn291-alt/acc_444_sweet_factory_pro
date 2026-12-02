import SwiftUI

struct JellyContractCatalog: View {
    @ObservedObject var store: Bz
    @State private var workshop = 0
    @State private var selected = 0
    @State private var weeklySelected = false

    var body: some View {
        let weekly = JellyContract.weekly(at: .now)
        let order = weeklySelected ? weekly : JellyContract.campaign[workshop][selected]
        ScrollView {
            VStack(alignment: .leading, spacing: 19) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 6) {
                            heading.fixedSize()
                            workshopPicker.fixedSize()
                        }
                        Spacer(minLength: 12)
                        weeklyButton.fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        heading.fixedSize(horizontal: false, vertical: true)
                        HStack(alignment: .top) {
                            workshopPicker
                            Spacer(minLength: 8)
                            weeklyButton
                        }
                    }
                }
                JellyTicket(order: order, perfect: store.v.jellyProgress?.stars[order.id]) {
                    NavigationLink {
                        JellyContractRoom(store: store, contract: order)
                    } label: {
                        Label("Open order", systemImage: "arrow.right")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(JellyKeyStyle(emphasized: true))
                    .accessibilityIdentifier(order.id)
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 5), spacing: 7) {
                    ForEach(JellyContract.campaign[workshop].indices, id: \.self) { index in
                        Button {
                            selected = index
                            weeklySelected = false
                        } label: {
                            Text(index + 1, format: .number)
                                .monospacedDigit()
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(JellyKeyStyle(emphasized: !weeklySelected && selected == index))
                        .accessibilityLabel(Text("Contract \(index + 1)"))
                        .accessibilityAddTraits(!weeklySelected && selected == index ? .isSelected : [])
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: 740)
            .frame(maxWidth: .infinity)
        }
        .background(JellyPalette.paper.ignoresSafeArea())
        .foregroundStyle(JellyPalette.ink)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var heading: some View {
        Text("Order desk").font(.system(.largeTitle, design: .serif).weight(.black))
            .accessibilityAddTraits(.isHeader)
    }

    private var workshopPicker: some View {
        Picker("Workshop", selection: $workshop) {
            ForEach(JellyContract.workshops.indices, id: \.self) { index in
                Text(lx(JellyContract.workshops[index])).tag(index)
            }
        }
        .tint(JellyPalette.ink)
        .onChange(of: workshop) { _, _ in selected = 0; weeklySelected = false }
    }

    private var weeklyButton: some View {
        Button("Weekly order") { weeklySelected.toggle() }
            .buttonStyle(JellyKeyStyle(emphasized: weeklySelected))
    }
}

struct JellyTicket<Action: View>: View {
    let order: JellyContract
    let perfect: Bool?
    @ViewBuilder var action: () -> Action

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    if order.week != nil {
                        Text("Weekly order").font(.system(.title2, design: .serif).weight(.heavy))
                    } else {
                        Text("Contract \(order.number + 1)").font(.system(.title2, design: .serif).weight(.heavy))
                    }
                    Text(lx(JellyContract.workshops[order.workshop])).font(.subheadline)
                }
                Spacer()
                Image(systemName: perfect == true ? "star.circle.fill" : perfect == false ? "checkmark.seal.fill" : "takeoutbag.and.cup.and.straw.fill")
                    .font(.system(size: 31))
                    .rotationEffect(.degrees(9))
                    .foregroundStyle(JellyPalette.red)
                    .accessibilityHidden(true)
            }
            if order.week != nil {
                Text("Same floor plan for everyone until Monday, 00:00 UTC.").font(.caption)
            }
            HStack(spacing: 8) {
                ForEach(Array(JellyFruit.allCases.enumerated()), id: \.offset) { index, fruit in
                    VStack(spacing: 4) {
                        JellySample(fruit: fruit).frame(width: 48)
                        Text(lx(fruit.title)).font(.caption.weight(.semibold))
                        Text(order.targets[index], format: .number).font(.system(.title3, design: .monospaced).weight(.bold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background(fruit.candyColor.opacity(0.10), in: Capsule())
                    .accessibilityElement(children: .combine)
                }
            }.padding(.vertical, 8)
            Canvas { context, size in
                let cut = Path { path in
                    path.move(to: CGPoint(x: 0, y: 1))
                    path.addLine(to: CGPoint(x: size.width, y: 1))
                }
                context.stroke(cut, with: .color(JellyPalette.red.opacity(0.46)), style: StrokeStyle(lineWidth: 1.4, dash: [4, 5]))
            }.frame(height: 2).accessibilityHidden(true)
            HStack {
                Text("Floor limit: \(order.budget)")
                Spacer()
                Text("\(order.seconds) s").monospacedDigit()
            }
            .font(.caption.weight(.semibold))
            .accessibilityElement(children: .combine)
            action()
        }
        .padding(19)
        .background(JellyPalette.cream, in: RoundedRectangle(cornerRadius: 16))
        .overlay(alignment: .leading) { Circle().fill(JellyPalette.paper).frame(width: 16).offset(x: -8).allowsHitTesting(false) }
        .overlay(alignment: .trailing) { Circle().fill(JellyPalette.paper).frame(width: 16).offset(x: 8).allowsHitTesting(false) }
        .shadow(color: JellyPalette.ink.opacity(0.13), radius: 5, y: 4)
    }
}

struct JellyKeyStyle: ButtonStyle {
    var emphasized = false
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.bold))
            .padding(.horizontal, 10)
            .frame(minHeight: 44)
            .foregroundStyle(emphasized ? JellyPalette.cream : JellyPalette.ink)
            .background(emphasized ? JellyPalette.ink : JellyPalette.cream, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(JellyPalette.ink.opacity(0.17), lineWidth: 1))
            .opacity(enabled ? (configuration.isPressed ? 0.72 : 1) : 0.46)
    }
}

struct JellyContractRoom: View {
    @ObservedObject var store: Bz
    let contract: JellyContract
    @AppStorage("workshopSoundEnabled") private var workshopSound = true
    @AppStorage("workshopMusicEnabled") private var workshopMusic = false
    @Environment(\.scenePhase) private var scenePhase
    @State private var line: JellyLine
    @State private var run: JellyRun
    @State private var tool: BeltDirection? = .right
    @State private var showGuide = false
    @State private var compare = false
    @State private var shipmentStatus: String?
    @State private var variantStatus: String?
    @State private var playing = false
    @State private var playback: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass

    init(store: Bz, contract: JellyContract) {
        self.store = store
        self.contract = contract
        let initial = store.v.jellyProgress?.line(.b, for: contract)
            ?? store.v.jellyProgress?.line(.a, for: contract) ?? contract.starterLine
        _line = State(initialValue: initial)
        _run = State(initialValue: JellyRun(contract: contract, line: initial))
    }

    #if DEBUG && targetEnvironment(simulator)
    init(store: Bz, contract: JellyContract, capture: ScreenshotLaunch) {
        self.init(store: store, contract: contract)
        switch capture {
        case .productionFloor:
            let connected = capture.connectedLine(for: contract)
            var paused = JellyRun(contract: contract, line: connected)
            for _ in 0..<10 { paused.step(contract: contract, line: connected) }
            _line = State(initialValue: connected)
            _run = State(initialValue: paused)
        case .comparison:
            if let rapid = store.v.jellyProgress?.line(.b, for: contract) {
                _run = State(initialValue: JellyRun.finish(contract: contract, line: rapid))
                _compare = State(initialValue: true)
            }
        default:
            break
        }
    }
    #endif

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(lx(JellyContract.workshops[contract.workshop]))
                        .font(.system(.largeTitle, design: .serif).weight(.black))
                        .accessibilityAddTraits(.isHeader)
                    if contract.id == "contract-1-1" {
                        Text("Connect all three fruit feeds to the packer. Run the compact packer first, then try the rapid model.")
                            .font(.subheadline)
                    }
                }
                targets
                if let perfect = store.v.jellyProgress?.stars[contract.id] {
                    Label(perfect ? LocalizedStringKey("Zero-defect shipment") : LocalizedStringKey("Shipped"), systemImage: perfect ? "star.fill" : "checkmark.circle.fill")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(JellyPalette.mint, in: RoundedRectangle(cornerRadius: 6))
                }
                if sizeClass == .regular {
                    HStack(alignment: .top, spacing: 20) {
                        floor.frame(maxWidth: .infinity)
                        VStack(alignment: .leading, spacing: 14) {
                            simulation
                            settings
                            variants
                        }.frame(width: 270)
                    }
                } else {
                    floor
                    simulation
                    settings
                    variants
                }
            }
            .padding(16)
            .frame(maxWidth: 1060)
            .frame(maxWidth: .infinity)
        }
        .background(JellyPalette.paper.ignoresSafeArea())
        .foregroundStyle(JellyPalette.ink)
        .navigationTitle(contract.week == nil ? String(localized: "Contract \(contract.number + 1)") : String(localized: "Weekly order"))
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $compare) { comparison }
        .onChange(of: playing) { _, isPlaying in
            WorkshopAudio.shared.setMusic(playing: isPlaying, enabled: workshopMusic)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { pause() }
        }
        .onDisappear(perform: pause)
    }

    private var targets: some View {
        HStack(spacing: 4) {
            ForEach(Array(JellyFruit.allCases.enumerated()), id: \.offset) { index, fruit in
                HStack(spacing: 5) {
                    JellySample(fruit: fruit, wrapped: run.packed[index] == contract.targets[index]).frame(width: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lx(fruit.title)).font(.caption)
                        Text("\(run.packed[index])/\(contract.targets[index])")
                            .font(.subheadline.monospacedDigit().bold())
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.vertical, 8)
        .background(JellyPalette.cream, in: RoundedRectangle(cornerRadius: 8))
    }

    private var floor: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Area used: \(line.footprint)/\(contract.budget)").font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(run.fits ? JellyPalette.ink : JellyPalette.red)
                Spacer()
                Toggle("Show solution arrows", isOn: $showGuide)
                    .font(.caption)
                    .fixedSize(horizontal: true, vertical: false)
                    .tint(JellyPalette.ink)
            }
            JellyDiorama(contract: contract, line: line, run: run, playing: playing, guide: showGuide, tile: tile)
            HStack(spacing: 5) {
                ForEach(BeltDirection.allCases, id: \.self) { direction in
                    toolButton(direction, image: direction.arrow, label: lx(direction.rawValue))
                }
                toolButton(nil, image: "eraser", label: lx("Erase"))
                Menu {
                    ForEach(JellyPacker.allCases, id: \.self) { packer in
                        Button(lx(packer.rawValue)) { line.packer = packer; reset() }
                    }
                } label: {
                    Label(lx(line.packer.rawValue), systemImage: "shippingbox")
                        .font(.caption.bold())
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 8)
                        .frame(minHeight: 44)
                        .background(JellyPalette.cream, in: RoundedRectangle(cornerRadius: 8))
                }
                .layoutPriority(1)
                .accessibilityLabel(Text("Packer: \(lx(line.packer.rawValue))"))
                .accessibilityIdentifier("packer-menu")
            }
        }
    }

    private func tile(_ index: Int) -> some View {
        let fruit = JellyContract.feeds.firstIndex(of: index)
        let belt = line.belts[index]
        let label = fruit.map { JellyFruit.allCases[$0].title }
            ?? (index == JellyContract.packingTile ? "Packer" : contract.walls.contains(index) ? "Wall" : belt?.rawValue ?? "Empty")
        return Button {
            guard line.belts[index] != tool else { return }
            line.belts[index] = tool
            WorkshopAudio.shared.play(.belt, enabled: workshopSound)
            reset()
        } label: {
            Rectangle().fill(.clear).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!contract.isEditable(index))
        .accessibilityLabel(Text("\(lx(label)), row \(index / JellyContract.columns + 1), column \(index % JellyContract.columns + 1)"))
        .accessibilityIdentifier("belt-\(index)")
    }

    private func toolButton(_ direction: BeltDirection?, image: String, label: String) -> some View {
        Button {
            tool = direction
        } label: {
            Image(systemName: image).frame(maxWidth: .infinity, minHeight: 44)
                .background(tool == direction ? JellyPalette.gold : JellyPalette.cream, in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(tool == direction ? .isSelected : [])
        .accessibilityIdentifier(direction.map { "tool-\($0.rawValue)" } ?? "tool-erase")
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Required recipe: \(ingredientList(contract.ingredientOrder))").font(.subheadline.bold())
            HStack(spacing: 4) {
                ForEach(line.ingredients.indices, id: \.self) { index in
                    Menu(lx(line.ingredients[index].rawValue)) {
                        ForEach(JellyIngredient.allCases, id: \.self) { ingredient in
                            Button(lx(ingredient.rawValue)) {
                                if let old = line.ingredients.firstIndex(of: ingredient) {
                                    line.ingredients.swapAt(index, old)
                                    reset()
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(JellyPalette.cream, in: RoundedRectangle(cornerRadius: 8))
                    .accessibilityLabel(Text("Ingredient \(index + 1): \(lx(line.ingredients[index].rawValue))"))
                    .accessibilityIdentifier("ingredient-\(index)")
                }
            }
            Text("Cycle: \(line.packer.secondsPerPack) s · Area: \(line.packer.footprint)").font(.caption)
            Text("Each feed releases a batch every \(contract.feedInterval) s.").font(.caption)
        }
        .padding(12)
        .background(JellyPalette.cream.opacity(0.58), in: RoundedRectangle(cornerRadius: 8))
    }

    @ViewBuilder private var simulationClock: some View {
        Circle().fill(playing ? JellyPalette.mint : JellyPalette.gold).frame(width: 8, height: 8)
            .accessibilityHidden(true)
        Text("Simulation · \(run.second)/\(contract.seconds) s").font(.subheadline.monospacedDigit().bold())
            .accessibilityIdentifier("simulation-clock")
    }

    @ViewBuilder private var simulationPlaybackButtons: some View {
        Button { playing ? pause() : play() } label: {
            Image(systemName: playing ? "pause.fill" : "play.fill")
        }
        .buttonStyle(JellyKeyStyle())
        .disabled(run.second == contract.seconds)
        .accessibilityLabel(playing ? Text("Pause line") : Text("Play line"))
        .accessibilityIdentifier("contract-play")
        Button("Step +1 s") { pause(); advance() }
            .buttonStyle(JellyKeyStyle())
            .disabled(run.second == contract.seconds)
            .accessibilityIdentifier("contract-step")
    }

    private var inlineSimulationHeader: some View {
        HStack {
            simulationClock
            Spacer(minLength: 0)
            simulationPlaybackButtons
        }
    }

    @ViewBuilder private var simulationHeader: some View {
        #if DEBUG && targetEnvironment(simulator)
        if ScreenshotLaunch.current == .productionFloor, contract.id == "contract-1-1", sizeClass == .regular {
            // The editor's fixed-width sidebar cannot fit the clock beside both buttons.
            VStack(alignment: .leading, spacing: 8) {
                HStack { simulationClock }
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Spacer(minLength: 0)
                    simulationPlaybackButtons
                }
            }
        } else {
            inlineSimulationHeader
        }
        #else
        inlineSimulationHeader
        #endif
    }

    private var simulation: some View {
        VStack(alignment: .leading, spacing: 8) {
            simulationHeader
            metrics(run)
            if let bottleneck = run.bottleneck(contract: contract, line: line) {
                Label(bottleneckText(bottleneck), systemImage: "exclamationmark.triangle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(JellyPalette.gold)
                    .accessibilityIdentifier("contract-bottleneck")
            }
            HStack(spacing: 6) {
                Button("Run to end") { pause(); run = JellyRun.finish(contract: contract, line: line) }
                    .disabled(run.second == contract.seconds)
                    .accessibilityIdentifier("contract-run")
                Button("Reset", action: reset)
                Button("Ship contract") {
                    let before = store.v.jellyProgress?.stars[contract.id]
                    store.perform { $0.shipJelly(line, contract: contract, now: $1) }
                    if before != store.v.jellyProgress?.stars[contract.id] {
                        WorkshopAudio.shared.play(.ship, enabled: workshopSound)
                    }
                    if contract.week != nil, JellyContract.weekly(at: .now).id != contract.id {
                        shipmentStatus = lx("This weekly order has closed.")
                    }
                }
                .disabled(!run.canShip(contract) || store.v.jellyProgress?.stars[contract.id] == true
                          || (store.v.jellyProgress?.stars[contract.id] == false && run.rejected > 0))
                .accessibilityIdentifier("contract-ship")
            }.buttonStyle(JellyKeyStyle())
            if let shipmentStatus { Text(shipmentStatus).font(.subheadline) }
        }
        .padding(10)
        .foregroundStyle(JellyPalette.cream)
        .background(JellyPalette.ink, in: RoundedRectangle(cornerRadius: 10))
    }

    private func advance() {
        let wasWaiting = run.waitingAtPacker
        withAnimation(reduceMotion ? nil : .linear(duration: 0.19)) {
            run.step(contract: contract, line: line)
        }
        if run.outputs.contains(where: \.rejected) {
            WorkshopAudio.shared.play(.reject, enabled: workshopSound)
        } else if run.waitingAtPacker && !wasWaiting {
            WorkshopAudio.shared.play(.jam, enabled: workshopSound)
        } else if !run.outputs.isEmpty {
            WorkshopAudio.shared.play(.pack, enabled: workshopSound)
        }
    }

    private func play() {
        guard !playing, run.second < contract.seconds else { return }
        playing = true
        playback = Task { @MainActor in
            while !Task.isCancelled && run.second < contract.seconds {
                try? await Task.sleep(for: .milliseconds(260))
                guard !Task.isCancelled else { return }
                advance()
            }
            playing = false
            playback = nil
        }
    }

    private func pause() {
        playback?.cancel()
        playback = nil
        playing = false
        WorkshopAudio.shared.setMusic(playing: false, enabled: workshopMusic)
    }

    private var variants: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Line variants").font(.headline)
            ForEach(JellyProgress.Slot.allCases, id: \.self) { slot in
                HStack {
                    Button("Save \(slot.rawValue)") {
                        store.perform { $0.saveJellyLine(line, slot: slot, contract: contract, now: $1) }
                        variantStatus = String(localized: "Variant \(slot.rawValue) saved.")
                    }
                    Spacer()
                    Button("Load \(slot.rawValue)") {
                        if let saved = store.v.jellyProgress?.line(slot, for: contract) {
                            line = saved
                            reset()
                        }
                    }
                    .disabled(store.v.jellyProgress?.line(slot, for: contract) == nil)
                }
            }
            Button("Compare A and B") { pause(); compare = true }
                .disabled(JellyProgress.Slot.allCases.contains { store.v.jellyProgress?.line($0, for: contract) == nil })
            if let variantStatus { Text(variantStatus).font(.subheadline) }
        }
        .padding(12)
        .background(JellyPalette.cream, in: RoundedRectangle(cornerRadius: 8))
    }

    private var comparison: some View {
        NavigationStack {
            ScrollView {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 12) { blueprintSheets }
                    VStack(spacing: 12) { blueprintSheets }
                }
                .padding(16)
                .frame(maxWidth: 1080)
                .frame(maxWidth: .infinity)
            }
            .background(JellyPalette.blue.ignoresSafeArea())
            .foregroundStyle(JellyPalette.cream)
            .navigationTitle("Compare lines")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(JellyPalette.blue, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar { Button("Done") { compare = false }.tint(JellyPalette.mint) }
        }
    }

    @ViewBuilder private var blueprintSheets: some View {
        ForEach(JellyProgress.Slot.allCases, id: \.self) { slot in
            if let saved = store.v.jellyProgress?.line(slot, for: contract) {
                let result = JellyRun.finish(contract: contract, line: saved)
                VStack(alignment: .leading, spacing: 9) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Variant \(slot.rawValue)").font(.system(.title2, design: .serif).weight(.black))
                            Text("\(lx(saved.packer.rawValue)) · \(saved.footprint)/\(contract.budget)")
                                .font(.caption.monospacedDigit())
                        }
                        Spacer(minLength: 2)
                        Image(systemName: result.canShip(contract) ? "checkmark.seal.fill" : "exclamationmark.triangle")
                            .foregroundStyle(JellyPalette.gold)
                            .accessibilityHidden(true)
                    }
                    JellyBlueprint(contract: contract, line: saved)
                    HStack(spacing: 4) {
                        ForEach(Array(JellyFruit.allCases.enumerated()), id: \.offset) { index, fruit in
                            HStack(spacing: 2) {
                                JellySample(fruit: fruit, wrapped: true).frame(width: 17)
                                Text(result.packed[index], format: .number)
                            }
                            .accessibilityLabel(Text(lx(fruit.title) + " " + String(result.packed[index])))
                            .frame(maxWidth: .infinity)
                        }
                    }.font(.caption.monospacedDigit().bold())
                    Divider().overlay(JellyPalette.mint.opacity(0.45))
                    metrics(result)
                    Text(ingredientList(saved.ingredients)).font(.caption)
                    if let issue = result.bottleneck(contract: contract, line: saved) {
                        Text(bottleneckText(issue)).font(.caption.weight(.semibold)).foregroundStyle(JellyPalette.gold)
                    }
                }
                .padding(10)
                .frame(minWidth: 146, maxWidth: .infinity, alignment: .leading)
                .background(JellyPalette.ink.opacity(0.48))
                .overlay(Rectangle().strokeBorder(JellyPalette.mint.opacity(0.72), style: StrokeStyle(lineWidth: 1, dash: [5, 3])))
            }
        }
    }

    private func metrics(_ result: JellyRun) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Packs/min: \(result.packsPerMinute, format: .number.precision(.fractionLength(1)))")
            Text("Idle: \(result.idleSeconds) s · Blocked: \(result.blockedSeconds) s")
            Text("Rejected: \(result.rejected)")
        }
        .font(.caption.monospacedDigit())
    }

    private func bottleneckText(_ issue: JellyRun.Bottleneck) -> String {
        switch issue {
        case .space: String(localized: "Floor area exceeded")
        case .route(let fruit): String(localized: "\(lx(JellyFruit.allCases[fruit].title)) feed is disconnected")
        case .recipe: String(localized: "Ingredient order causes rejects")
        case .packing: String(localized: "Bottleneck at the packer")
        }
    }

    private func ingredientList(_ ingredients: [JellyIngredient]) -> String {
        ingredients.map { lx($0.rawValue) }.joined(separator: " → ")
    }

    private func reset() {
        pause()
        run = JellyRun(contract: contract, line: line)
        shipmentStatus = nil
        variantStatus = nil
    }
}
