import AVFoundation
import SwiftUI

enum JellyPalette {
    static let ink = Color(red: 0.13, green: 0.22, blue: 0.24)
    static let cream = Color(red: 1, green: 0.96, blue: 0.86)
    static let paper = Color(red: 0.97, green: 0.91, blue: 0.78)
    static let gold = Color(red: 1, green: 0.73, blue: 0.31)
    static let red = Color(red: 0.72, green: 0.22, blue: 0.20)
    static let mint = Color(red: 0.61, green: 0.83, blue: 0.73)
    static let blue = Color(red: 0.09, green: 0.23, blue: 0.31)
}

extension JellyFruit {
    var candyColor: Color {
        switch self {
        case .berry: Color(red: 0.62, green: 0.22, blue: 0.67)
        case .peach: Color(red: 0.92, green: 0.31, blue: 0.36)
        case .citrus: Color(red: 0.99, green: 0.60, blue: 0.17)
        }
    }

    var candyDepth: Color {
        switch self {
        case .berry: Color(red: 0.30, green: 0.14, blue: 0.44)
        case .peach: Color(red: 0.58, green: 0.15, blue: 0.21)
        case .citrus: Color(red: 0.68, green: 0.29, blue: 0.08)
        }
    }
}

struct JellySample: View {
    let fruit: JellyFruit
    var wrapped = false
    var rejected = false

    var body: some View {
        Canvas { context, size in
            var drawing = context
            drawing.scaleBy(x: size.width / 40, y: size.height / 40)
            Self.draw(in: drawing, fruit: fruit, wrapped: wrapped, rejected: rejected)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    static func draw(in drawing: GraphicsContext, fruit: JellyFruit, wrapped: Bool = false, rejected: Bool = false) {
        let face: Path
        switch fruit {
        case .berry:
            face = JellyDrawing.polygon([(20, 2), (36, 11), (36, 27), (20, 35), (4, 27), (4, 11)])
        case .peach:
            face = Path(roundedRect: CGRect(x: 4, y: 3, width: 32, height: 31), cornerRadius: 9)
        case .citrus:
            face = JellyDrawing.polygon([(19, 2), (24, 4), (37, 26), (35, 32), (30, 35), (9, 35), (3, 31), (3, 26), (15, 5)])
        }
        drawing.fill(Path(ellipseIn: CGRect(x: 1, y: 28, width: 38, height: 11)), with: .color(.black.opacity(0.23)))
        var depth = drawing
        depth.translateBy(x: 0, y: 3)
        depth.fill(face, with: .color(fruit.candyDepth))
        drawing.fill(face, with: .linearGradient(
            Gradient(colors: [fruit.candyColor.opacity(0.76), fruit.candyColor, fruit.candyDepth]),
            startPoint: CGPoint(x: 8, y: 4), endPoint: CGPoint(x: 31, y: 35)
        ))
        drawing.stroke(face, with: .color(.white.opacity(0.52)), lineWidth: 0.9)
        drawing.fill(Path(ellipseIn: CGRect(x: 12, y: 8, width: 12, height: 4)), with: .color(.white.opacity(0.38)))
        for (x, y) in [(25.0, 15.0), (15, 21), (23, 26)] {
            drawing.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 2, height: 2)), with: .color(.white.opacity(0.48)))
        }
        if wrapped {
            drawing.fill(Path(roundedRect: CGRect(x: 0, y: 0, width: 40, height: 37), cornerRadius: 7), with: .color(JellyPalette.cream.opacity(0.35)))
            drawing.stroke(Path(roundedRect: CGRect(x: 1, y: 1, width: 38, height: 35), cornerRadius: 6), with: .color(JellyPalette.cream), lineWidth: 2)
            drawing.stroke(JellyDrawing.polyline([(3, 6), (37, 6)]), with: .color(.white), style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
        }
        if rejected {
            drawing.stroke(JellyDrawing.polyline([(8, 8), (32, 31)]), with: .color(JellyPalette.cream), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        }
    }
}

enum JellyDrawing {
    static func polyline(_ points: [(Double, Double)]) -> Path {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: CGPoint(x: first.0, y: first.1))
            for (x, y) in points.dropFirst() { path.addLine(to: CGPoint(x: x, y: y)) }
        }
    }

    static func polygon(_ points: [(Double, Double)]) -> Path {
        var path = polyline(points)
        path.closeSubpath()
        return path
    }

    static func fill(_ drawing: GraphicsContext, _ x: Double, _ y: Double, _ width: Double, _ height: Double,
                     _ radius: Double, _ color: Color) {
        drawing.fill(Path(roundedRect: CGRect(x: x, y: y, width: width, height: height), cornerRadius: radius), with: .color(color))
    }

    static func arrow(_ drawing: GraphicsContext, color: Color, x: Double = 0, y: Double = 0, width: Double = 1.8) {
        drawing.stroke(polyline([(x-7,y), (x+7,y), (x+3,y-4), (x+7,y), (x+3,y+4)]),
                       with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }
}

private enum JellyStageLayout {
    static let size = CGSize(width: 420, height: 306)
    static let cell = CGSize(width: 56, height: 51)

    static func center(_ tile: Int) -> CGPoint {
        CGPoint(x: 42 + tile % JellyContract.columns * 56, y: 39 + tile / JellyContract.columns * 51)
    }

    static func angle(_ direction: BeltDirection) -> Angle {
        switch direction {
        case .right: .zero
        case .down: .degrees(90)
        case .left: .degrees(180)
        case .up: .degrees(-90)
        }
    }
}

struct JellyDiorama<Tile: View>: View {
    let contract: JellyContract
    let line: JellyLine
    let run: JellyRun
    let playing: Bool
    let guide: Bool
    @ViewBuilder var tile: (Int) -> Tile
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let factor = geometry.size.width / JellyStageLayout.size.width
            let jam = run.waitingAtPacker || (run.second == contract.seconds && run.blockedSeconds > 0 && !run.canShip(contract))
            ZStack(alignment: .topLeading) {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !playing || reduceMotion)) { timeline in
                    Canvas { context, _ in
                        var drawing = context
                        drawing.scaleBy(x: factor, y: factor)
                        drawBoard(drawing, time: playing && !reduceMotion ? timeline.date.timeIntervalSinceReferenceDate : 0, jam: jam)
                    }.accessibilityHidden(true)
                }
                ForEach(run.parcels) { parcel in
                    let center = JellyStageLayout.center(parcel.tile)
                    JellySample(fruit: JellyFruit.allCases[parcel.fruit])
                        .frame(width: 27 * factor)
                        .position(x: center.x * factor, y: (center.y - 6) * factor)
                        .transition(.opacity)
                }
                ForEach(run.outputs) { output in
                    JellyOutputMotion(output: output, scale: factor, reduceMotion: reduceMotion)
                }
                ForEach(0..<JellyContract.tileCount, id: \.self) { index in
                    let center = JellyStageLayout.center(index)
                    tile(index)
                        .frame(width: JellyStageLayout.cell.width * factor, height: JellyStageLayout.cell.height * factor)
                        .position(x: center.x * factor, y: center.y * factor)
                }
            }
        }
        .aspectRatio(JellyStageLayout.size.width / JellyStageLayout.size.height, contentMode: .fit)
    }

    private func drawBoard(_ drawing: GraphicsContext, time: Double, jam: Bool) {
        typealias Mark = JellyDrawing
        Mark.fill(drawing, 1, 8, 418, 297, 18, JellyPalette.ink.opacity(0.39))
        Mark.fill(drawing, 1, 0, 418, 298, 18, JellyPalette.ink)
        Mark.fill(drawing, 7, 5, 406, 282, 14, Color(red: 0.83, green: 0.67, blue: 0.45))
        Mark.fill(drawing, 10, 7, 400, 273, 12, Color(red: 0.93, green: 0.79, blue: 0.56))
        Mark.fill(drawing, 12, 9, 396, 261, 10, Color(red: 0.98, green: 0.85, blue: 0.64))
        let walls = contract.walls
        let reference = guide ? contract.referenceBelts : [:]
        for index in 0..<JellyContract.tileCount {
            var part = drawing
            let center = JellyStageLayout.center(index)
            part.translateBy(x: center.x, y: center.y)
            Mark.fill(part, -26, -24, 52, 48, 4, index.isMultiple(of: 2) ? .white.opacity(0.20) : .white.opacity(0.06))
            if walls.contains(index) {
                drawCrate(part)
            } else if let direction = line.belts[index] {
                var belt = part
                belt.rotate(by: JellyStageLayout.angle(direction))
                drawBelt(belt, time: time, stopped: run.stalledTiles.contains(index))
                if let expected = reference[index], expected != direction {
                    part.translateBy(x: 18, y: -17)
                    Mark.fill(part, -10, -9, 20, 18, 6, JellyPalette.gold)
                    part.rotate(by: JellyStageLayout.angle(expected))
                    Mark.arrow(part, color: JellyPalette.ink, width: 1.4)
                }
            } else if let direction = reference[index] {
                part.rotate(by: JellyStageLayout.angle(direction))
                Mark.arrow(part, color: JellyPalette.ink.opacity(0.64))
            } else if !JellyContract.feeds.contains(index) && index != JellyContract.packingTile {
                for (x,y) in [(-20.0,-17.0), (20,-17), (20,17), (-20,17)] {
                    Mark.fill(part, x, y, 3, 3, 1, JellyPalette.ink.opacity(0.22))
                }
            }
        }
        for (index, feed) in JellyContract.feeds.enumerated() {
            var part = drawing
            let center = JellyStageLayout.center(feed)
            part.translateBy(x: center.x, y: center.y)
            drawHopper(part, fruit: JellyFruit.allCases[index], disconnected: run.paths[index].isEmpty)
        }
        var machine = drawing
        let center = JellyStageLayout.center(JellyContract.packingTile)
        machine.translateBy(x: center.x, y: center.y)
        drawPacker(machine, jam: jam)
        for x in [20.0, 399] {
            Mark.fill(drawing, x, 283, 4, 4, 2, JellyPalette.cream.opacity(0.55))
        }
    }

    private func drawCrate(_ drawing: GraphicsContext) {
        typealias Mark = JellyDrawing
        Mark.fill(drawing, -24, -18, 48, 41, 5, JellyPalette.ink.opacity(0.25))
        Mark.fill(drawing, -23, -22, 46, 39, 5, Color(red: 0.59, green: 0.40, blue: 0.26))
        Mark.fill(drawing, -20, -20, 40, 31, 4, Color(red: 0.83, green: 0.60, blue: 0.35))
        for y in [-12.0, -3, 6] {
            drawing.stroke(Mark.polyline([(-19,y),(19,y)]), with: .color(JellyPalette.ink.opacity(0.26)), lineWidth: 1)
        }
        drawing.stroke(Mark.polyline([(-19,13),(19,-19)]), with: .color(JellyPalette.cream.opacity(0.43)), lineWidth: 3)
    }

    private func drawBelt(_ drawing: GraphicsContext, time: Double, stopped: Bool) {
        typealias Mark = JellyDrawing
        Mark.fill(drawing, -27, -16, 54, 38, 6, JellyPalette.ink.opacity(0.25))
        Mark.fill(drawing, -28, -19, 56, 37, 5, JellyPalette.ink)
        Mark.fill(drawing, -27, -12, 54, 23, 2, Color(red: 0.20, green: 0.36, blue: 0.36))
        var rollers = drawing
        rollers.clip(to: Path(CGRect(x: -26, y: -12, width: 52, height: 24)))
        let phase = stopped ? 0 : (time * 22).truncatingRemainder(dividingBy: 9)
        for index in -3...3 {
            let x = Double(index * 9) + phase - 3
            Mark.fill(rollers, x, -11, 5.5, 23, 2, Color(red: 0.63, green: 0.75, blue: 0.71))
            Mark.fill(rollers, x + 0.7, -10, 1.2, 21, 0.5, .white.opacity(0.58))
        }
        for y in [-17.0, 13] {
            Mark.fill(drawing, -25, y, 50, 2.8, 1, JellyPalette.mint.opacity(0.75))
        }
        Mark.fill(drawing, -10, -6, 20, 12, 4, JellyPalette.ink)
        Mark.arrow(drawing, color: JellyPalette.cream, width: 1.5)
    }

    private func drawHopper(_ drawing: GraphicsContext, fruit: JellyFruit, disconnected: Bool) {
        typealias Mark = JellyDrawing
        Mark.fill(drawing, -23, -19, 49, 42, 7, JellyPalette.ink.opacity(0.29))
        Mark.fill(drawing, -23, -21, 45, 37, 8, fruit.candyDepth)
        Mark.fill(drawing, -21, -22, 39, 32, 7, fruit.candyColor)
        Mark.fill(drawing, -16, -18, 28, 19, 6, JellyPalette.cream.opacity(0.8))
        for (x, y) in [(-12.0,-15.0),(-4,-13),(4,-16),(-9,-7),(0,-7)] {
            Mark.fill(drawing, x, y, 7, 7, fruit == .peach ? 2 : 3.5, fruit.candyColor)
        }
        Mark.fill(drawing, 11, -7, 16, 13, 3, JellyPalette.ink)
        Mark.arrow(drawing, color: disconnected ? JellyPalette.gold : JellyPalette.cream, x: 18, width: 1.3)
    }

    private func drawPacker(_ drawing: GraphicsContext, jam: Bool) {
        typealias Mark = JellyDrawing
        let shell = jam ? JellyPalette.red : line.packer == .rapid
            ? Color(red: 0.18, green: 0.52, blue: 0.47) : Color(red: 0.79, green: 0.38, blue: 0.24)
        // The two chutes lead to different trays, so a reject has a distinct trajectory.
        Mark.fill(drawing, -27, -20, 55, 48, 7, JellyPalette.ink.opacity(0.32))
        Mark.fill(drawing, -25, -24, 51, 45, 7, JellyPalette.ink)
        Mark.fill(drawing, -25, -26, 48, 38, 7, shell)
        Mark.fill(drawing, -20, -22, 37, 14, 4, JellyPalette.cream)
        let active = run.inPacker != nil || run.outputs.contains { $0.tile == JellyContract.packingTile }
        Mark.fill(drawing, -19, -5, 37, 15, 3, JellyPalette.ink)
        let jaw = active ? min(8.0, Double(max(0, line.packer.secondsPerPack - max(0, run.packingEnds - run.second))) * 3) : 0
        Mark.fill(drawing, -17, -4 + jaw, 33, 3, 1, JellyPalette.gold)
        // A dial tracks the jaw and a separate lamp signals the actual belt state.
        let dial = Path(ellipseIn: CGRect(x: -17, y: -21, width: 13, height: 12))
        drawing.stroke(dial, with: .color(JellyPalette.ink.opacity(0.65)), lineWidth: 0.9)
        let needleX = jam ? -6.0 : -14 + jaw * 0.75
        drawing.stroke(Mark.polyline([(-10.5, -14), (needleX, -18.4)]),
                       with: .color(jam ? JellyPalette.red : JellyPalette.ink), lineWidth: 1.4)
        Mark.fill(drawing, 2, -19, 10, 7, 3.5, JellyPalette.ink)
        Mark.fill(drawing, 4, -18, 6, 5, 2.5, jam ? JellyPalette.gold : active ? JellyPalette.mint : JellyPalette.cream.opacity(0.55))
        Mark.fill(drawing, -24, 19, 20, 23, 4, JellyPalette.red)
        Mark.fill(drawing, 3, 19, 20, 23, 4, JellyPalette.mint)
        for x in [-22.0, -16, -10, 5, 11, 17] {
            drawing.stroke(Mark.polyline([(x,21),(x+3,28)]), with: .color(JellyPalette.ink.opacity(0.42)), lineWidth: 1.3)
        }
        drawing.stroke(Mark.polyline([(-18,32),(-11,38),(-11,32),(-18,38)]), with: .color(JellyPalette.cream), lineWidth: 1.5)
        drawing.stroke(Mark.polyline([(8,34),(12,38),(19,31)]), with: .color(JellyPalette.ink), lineWidth: 1.5)
    }
}

private struct JellyOutputMotion: View {
    let output: JellyRun.Output
    let scale: Double
    let reduceMotion: Bool
    @State private var landed = false

    var body: some View {
        let start = JellyStageLayout.center(output.tile)
        let isPacker = output.tile == JellyContract.packingTile
        let end = CGPoint(x: start.x + (isPacker ? (output.rejected ? -14 : 14) : -13),
                          y: start.y + (isPacker ? 33 : 17))
        let point = landed || reduceMotion ? end : start
        JellySample(fruit: JellyFruit.allCases[output.fruit], wrapped: !output.rejected, rejected: output.rejected)
            .frame(width: 18 * scale)
            .rotationEffect(.degrees((landed || reduceMotion) && output.rejected ? -33 : 0))
            .position(x: point.x * scale, y: point.y * scale)
            .allowsHitTesting(false)
            .onAppear { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { landed = true } }
    }
}

struct JellyBlueprint: View {
    let contract: JellyContract
    let line: JellyLine

    private var canvasHeight: Double {
        #if DEBUG && targetEnvironment(simulator)
        if ScreenshotLaunch.current == .comparison {
            // The last row is centered at y = 243, and a vertical belt extends to y = 270.3 with its stroke.
            return 290
        }
        #endif
        return 268
    }

    var body: some View {
        let height = canvasHeight
        let rulingBottom = height - 11
        Canvas { context, size in
            var drawing = context
            drawing.scaleBy(x: size.width / 420, y: size.height / CGFloat(height))
            let ruling = JellyPalette.mint.opacity(0.28)
            for x in stride(from: 14.0, through: 406, by: 14) {
                drawing.stroke(JellyDrawing.polyline([(x,12),(x,rulingBottom)]), with: .color(ruling), lineWidth: 0.45)
            }
            for y in stride(from: 11.0, through: rulingBottom + 3, by: 12.75) {
                drawing.stroke(JellyDrawing.polyline([(11,y),(409,y)]), with: .color(ruling), lineWidth: 0.45)
            }
            let walls = contract.walls
            for index in 0..<JellyContract.tileCount {
                let point = JellyStageLayout.center(index)
                var part = drawing
                part.translateBy(x: point.x, y: point.y)
                if walls.contains(index) {
                    part.stroke(Path(CGRect(x: -16, y: -14, width: 32, height: 28)), with: .color(ruling), lineWidth: 2.5)
                    part.stroke(JellyDrawing.polyline([(-16,-14),(16,14),(16,-14),(-16,14)]), with: .color(ruling), lineWidth: 1.4)
                } else if let direction = line.belts[index] {
                    part.rotate(by: JellyStageLayout.angle(direction))
                    part.stroke(Path(roundedRect: CGRect(x: -26, y: -12, width: 52, height: 24), cornerRadius: 3), with: .color(JellyPalette.mint), lineWidth: 2.6)
                    JellyDrawing.arrow(part, color: JellyPalette.mint, width: 3)
                } else if index == JellyContract.packingTile {
                    part.stroke(Path(CGRect(x: -21, y: -17, width: 42, height: 34)), with: .color(JellyPalette.gold), lineWidth: 3.6)
                    part.stroke(JellyDrawing.polyline([(-12,-5),(12,-5), (12,6),(-12,6),(-12,-5)]), with: .color(JellyPalette.gold), lineWidth: 2.8)
                } else if let fruit = JellyContract.feeds.firstIndex(of: index) {
                    part.stroke(Path(ellipseIn: CGRect(x: -14, y: -14, width: 28, height: 28)), with: .color(JellyFruit.allCases[fruit].candyColor), lineWidth: 4)
                }
            }
        }
        .aspectRatio(CGFloat(420 / height), contentMode: .fit)
        .accessibilityHidden(true)
    }
}

struct JellyOnboarding: View {
    let finish: (Bool) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0
    @State private var position = 0.0

    private let titles: [LocalizedStringKey] = ["Jelly takes shape", "Set the belts in motion", "Fill your first ticket"]
    private let summaries: [LocalizedStringKey] = [
        "Three fruits go through three different molds.",
        "Turn the rollers to guide each batch toward the packer.",
        "Connect the feeds and see whether the packer can keep up."
    ]

    var body: some View {
        GeometryReader { geometry in
            let short = geometry.size.height < 500
            let sensitivity = min(320, geometry.size.width * 0.66)
            ZStack {
                JellyOnboardingArt(position: reduceMotion ? Double(page) : position, backdropOnly: true)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                VStack(spacing: short ? 3 : 12) {
                    HStack {
                        Text(verbatim: sweetFactoryName).font(.system(.headline, design: .serif).weight(.black))
                        Spacer()
                        Button("Skip") { finish(false) }
                            .buttonStyle(JellyKeyStyle())
                            .accessibilityIdentifier("onboarding-skip")
                    }
                    Group {
                        if short {
                            HStack(spacing: 18) { art; copy }
                        } else {
                            VStack(spacing: 12) { art; copy }
                        }
                    }
                    .frame(maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 12)
                        .onChanged { gesture in
                            guard !reduceMotion, abs(gesture.translation.width) > abs(gesture.translation.height) else { return }
                            position = min(3, max(0, Double(page) - gesture.translation.width / sensitivity))
                        }
                        .onEnded { gesture in
                            guard abs(gesture.translation.width) >= abs(gesture.translation.height) else { go(to: page); return }
                            let change = gesture.translation.width
                            let predicted = gesture.predictedEndTranslation.width
                            if change < -sensitivity * 0.30 || predicted < -sensitivity * 0.52 {
                                go(to: page + 1)
                            } else if change > sensitivity * 0.30 || predicted > sensitivity * 0.52 {
                                go(to: page - 1)
                            } else {
                                go(to: page)
                            }
                        })
                    HStack(spacing: 12) {
                        Button { go(to: page - 1) } label: { Image(systemName: "arrow.left") }
                            .buttonStyle(JellyKeyStyle())
                            .accessibilityLabel(Text("Previous"))
                            .accessibilityIdentifier("onboarding-back")
                            .disabled(page == 0)
                        HStack(spacing: 5) {
                            ForEach(titles.indices, id: \.self) { index in
                                Capsule().fill(JellyPalette.ink.opacity(index == page ? 1 : 0.28))
                                    .frame(width: index == page ? 18 : 6, height: 6)
                            }
                        }.accessibilityLabel(Text("Page \(page + 1) of \(titles.count)"))
                        Spacer(minLength: 0)
                        Button { go(to: page + 1) } label: {
                            Label(page == titles.count - 1 ? LocalizedStringKey("Open first order") : LocalizedStringKey("Next"), systemImage: "arrow.right")
                        }
                        .buttonStyle(JellyKeyStyle(emphasized: true))
                        .accessibilityIdentifier("onboarding-next")
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, short ? 5 : 15)
                .frame(maxWidth: short ? 780 : 650)
            }
        }
        .foregroundStyle(JellyPalette.ink)
    }

    private var art: some View {
        JellyOnboardingArt(position: reduceMotion ? Double(page) : position)
            .aspectRatio(1.09, contentMode: .fit)
            .frame(maxWidth: 510, maxHeight: .infinity)
            .accessibilityHidden(true)
    }

    private var copy: some View {
        VStack(spacing: 8) {
            Text(titles[page])
                .font(.system(.largeTitle, design: .serif).weight(.black))
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("onboarding-title")
            Text(summaries[page]).font(.body)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func go(to next: Int) {
        if next == titles.count { finish(true); return }
        page = max(0, min(next, titles.count - 1))
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.27)) { position = Double(page) }
    }
}

private struct JellyOnboardingArt: View, Animatable {
    var position: Double
    var backdropOnly = false
    var animatableData: Double {
        get { position }
        set { position = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let backgrounds: [(Double, Double, Double)] = [
                (0.99, 0.79, 0.69), (0.69, 0.88, 0.79), (1, 0.84, 0.56), (0.97, 0.91, 0.78)
            ]
            if backdropOnly {
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(mix(backgrounds)))
                return
            }
            typealias Mark = JellyDrawing
            var drawing = context
            drawing.scaleBy(x: size.width / 400, y: size.height / 366)
            let beltWeight = max(0, 1 - abs(position - 1))
            let moldWeight = max(0, 1 - position)
            let ticketWeight = max(0, position - 1)
            let heroX = value([204, 207, 204, 238])
            let heroY = value([143, 166, 157, 181])
            let heroRadius = value([48, 37, 42, 27])

            for i in 0..<18 {
                let x = Double((i * 73 + 24) % 372) + 10
                let y = Double((i * 43 + 29) % 330) + 14
                Mark.fill(drawing, x + position * Double(i % 3 - 1) * 7, y, i.isMultiple(of: 3) ? 5 : 3, i.isMultiple(of: 3) ? 5 : 3, 3,
                          (i.isMultiple(of: 2) ? JellyPalette.red : JellyPalette.ink).opacity(0.13))
            }

            var mold = drawing
            mold.opacity = moldWeight
            mold.translateBy(x: 0, y: -position * 55)
            Mark.fill(mold, 94, 258, 217, 51, 15, JellyPalette.ink.opacity(0.22))
            Mark.fill(mold, 91, 249, 218, 48, 13, JellyPalette.ink)
            Mark.fill(mold, 105, 242, 188, 39, 12, JellyPalette.cream)
            for x in [142.0, 200, 257] {
                Mark.fill(mold, x - 21, 248, 42, 23, 8, JellyPalette.red.opacity(0.84))
                Mark.fill(mold, x - 15, 250, 30, 13, 6, JellyPalette.ink)
            }
            Mark.fill(mold, 127, 65, 146, 44, 13, JellyPalette.ink)
            Mark.fill(mold, 131, 57, 138, 39, 12, JellyPalette.red)
            Mark.fill(mold, 146, 64, 109, 10, 4, JellyPalette.cream.opacity(0.6))
            Mark.fill(mold, 177, 91, 47, 28, 8, JellyPalette.ink)
            Mark.fill(mold, 189, 112, 22, 23, 8, JellyPalette.red)
            for x in [116.0, 280] {
                Mark.fill(mold, x, 101, 7, 152, 3, JellyPalette.ink.opacity(0.46))
            }

            var conveyor = drawing
            conveyor.opacity = max(beltWeight, ticketWeight * 0.40)
            conveyor.translateBy(x: (position - 1) * 18, y: 205 + ticketWeight * 28)
            Mark.fill(conveyor, 22, 11, 350, 47, 12, JellyPalette.ink.opacity(0.26))
            Mark.fill(conveyor, 20, -8, 356, 51, 13, JellyPalette.ink)
            for i in 0..<21 {
                let x = 26 + Double(i) * 16
                Mark.fill(conveyor, x, 0, 12, 31, 3, JellyPalette.mint)
                Mark.fill(conveyor, x + 1.5, 1, 2, 28, 1, .white.opacity(0.6))
            }
            Mark.arrow(conveyor, color: JellyPalette.cream, x: 345, y: 16, width: 3)
            for x in [48.0, 326] { Mark.fill(conveyor, x, 41, 12, 23, 3, JellyPalette.ink) }

            var ticket = drawing
            ticket.opacity = min(1, ticketWeight)
            ticket.translateBy(x: 202 + (2 - position) * 73, y: 173 - (2 - position) * 21)
            ticket.rotate(by: .degrees(-7 + (position - 2) * 11))
            Mark.fill(ticket, -127, -108, 258, 223, 18, JellyPalette.ink.opacity(0.21))
            Mark.fill(ticket, -131, -114, 258, 222, 17, JellyPalette.cream)
            Mark.fill(ticket, -103, -90, 94, 8, 3, JellyPalette.ink)
            Mark.fill(ticket, -103, -72, 58, 4, 2, JellyPalette.ink.opacity(0.32))
            Mark.fill(ticket, 74, -91, 26, 22, 4, JellyPalette.red)
            for x in stride(from: -102.0, through: 96, by: 10) { Mark.fill(ticket, x, 60, 6, 2, 1, JellyPalette.red.opacity(0.64)) }
            Mark.fill(ticket, -103, 78, 64, 7, 3, JellyPalette.ink.opacity(0.42))
            Mark.fill(ticket, 46, 74, 57, 17, 3, JellyPalette.mint)

            for (index, fruit) in [JellyFruit.berry, .citrus].enumerated() {
                var sample = drawing
                sample.opacity = min(1, max(beltWeight, ticketWeight))
                let x = (index == 0 ? 111.0 : 295.0) + (position - 1) * (index == 0 ? 12 : -13)
                let y = value([204, 182, 180, 193])
                let extent = value([28, 59, 52, 37])
                sample.translateBy(x: x - extent / 2, y: y - extent / 2)
                sample.scaleBy(x: extent / 40, y: extent / 40)
                JellySample.draw(in: sample, fruit: fruit)
            }

            let points = (0..<72).map { index -> (Double, Double) in
                let angle = Double(index) * Double.pi / 36 - Double.pi / 2
                let segment = Double.pi / 3
                let sector = (angle + Double.pi * 3).truncatingRemainder(dividingBy: segment) - segment / 2
                let hex = cos(segment / 2) / cos(sector)
                let square = pow(pow(abs(cos(angle)), 4) + pow(abs(sin(angle)), 4), -0.25)
                let contour = value([1.0, hex, square, hex])
                return (heroX + cos(angle) * heroRadius * contour, heroY + sin(angle) * heroRadius * contour)
            }
            let hero = Mark.polygon(points)
            var depth = drawing
            depth.translateBy(x: 0, y: 8)
            depth.fill(hero, with: .color(mix([(0.63,0.19,0.25),(0.37,0.18,0.48),(0.60,0.32,0.08),(0.14,0.40,0.34)])))
            drawing.fill(hero, with: .linearGradient(Gradient(colors: [
                mix([(1,0.56,0.55),(0.77,0.44,0.89),(1,0.83,0.37),(0.53,0.82,0.69)]),
                mix([(0.92,0.26,0.35),(0.51,0.26,0.66),(0.96,0.53,0.14),(0.30,0.61,0.49)])
            ]), startPoint: CGPoint(x: heroX - 28, y: heroY - 38),
            endPoint: CGPoint(x: heroX + 28, y: heroY + 36)))
            drawing.stroke(hero, with: .color(.white.opacity(0.65)), lineWidth: 2)
            drawing.fill(Path(ellipseIn: CGRect(x: heroX - 18, y: heroY - heroRadius * 0.61, width: 25, height: 9)), with: .color(.white.opacity(0.46)))
        }
    }

    private func value(_ values: [Double]) -> Double {
        let start = min(values.count - 2, max(0, Int(position)))
        let fraction = position - Double(start)
        return values[start] + (values[start + 1] - values[start]) * fraction
    }

    private func mix(_ stops: [(Double, Double, Double)]) -> Color {
        Color(red: value(stops.map { $0.0 }), green: value(stops.map { $0.1 }), blue: value(stops.map { $0.2 }))
    }
}


@MainActor
final class WorkshopAudio {
    static let shared = WorkshopAudio()

    enum Cue: String {
        case belt, pack, reject, jam, ship
    }

    private var cues: [Cue: AVAudioPlayer] = [:]
    private var music: AVAudioPlayer?
    private let gate = WorkshopAudioGate(arguments: ProcessInfo.processInfo.arguments)

    private func player(_ resource: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "wav", subdirectory: "WorkshopAudio") else { return nil }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
        return try? AVAudioPlayer(contentsOf: url)
    }

    func play(_ cue: Cue, enabled: Bool) {
        guard gate.allowsPlayback(enabled: enabled), let voice = cues[cue] ?? player(cue.rawValue) else { return }
        cues[cue] = voice
        voice.currentTime = 0
        voice.play()
    }

    func setMusic(playing: Bool, enabled: Bool) {
        guard gate.allowsPlayback(enabled: enabled, active: playing) else {
            music?.pause()
            return
        }
        if music == nil {
            music = player("workshop")
            music?.numberOfLoops = -1
        }
        music?.play()
    }
}
