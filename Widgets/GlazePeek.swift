import SwiftUI
import WidgetKit

struct Wn: TimelineEntry { var date: Date; var v: Vv; var exists: Bool }
struct Hk: TimelineProvider {
    func placeholder(in context:Context) -> Wn { .init(date:Date(),v:Vv(),exists:false) }
    func getSnapshot(in context:Context,completion:@escaping(Wn)->Void) { completion(read(Date())) }
    func read(_ date: Date) -> Wn {
        if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier:sfGroup)?.appendingPathComponent("factory.json"), let data = try? Data(contentsOf:url), var s = try? JSONDecoder().decode(Vv.self,from:data), s.valid {
            let earned = s.advance(date.timeIntervalSince1970); s.away += earned
            return .init(date:date,v:s,exists:true)
        }
        return .init(date:date,v:Vv(),exists:false)
    }
    func getTimeline(in context:Context,completion:@escaping(Timeline<Wn>)->Void) {
        let now = Date(); let first = read(now)
        var dates = (0...24).map { now.addingTimeInterval(Double($0)*300) }
        dates += first.v.orders.compactMap{ $0.status == 1 ? $0.end.map{Date(timeIntervalSince1970:$0)} : nil }.filter{$0 > now}
        completion(Timeline(entries:dates.sorted().map{read($0)},policy:.after(now.addingTimeInterval(3600))))
    }
}
struct Tu: View {
    var e: Wn
    @Environment(\.widgetFamily) var family
    var order: Jp? { e.v.orders.filter{$0.status == 1 || $0.status == 2}.sorted{($0.end ?? 0)<($1.end ?? 0)}.first }
    var readyCount: Int { e.v.orders.filter { $0.status == 2 }.count }
    var body: some View {
        Group {
            if !e.exists { VStack(alignment:.leading,spacing:8) { Label(sweetFactoryName,systemImage:"building.2.fill").font(.headline); Text(lx("Open your factory to begin")).font(.caption) } }
            else if family == .accessoryRectangular { lock }
            else if family == .accessoryCircular { Gauge(value:Double(e.v.orders.filter{$0.status == 2}.count),in:0...6) { Image(systemName:"shippingbox.fill") } currentValueLabel:{ Text("\(e.v.orders.filter{$0.status == 2}.count)") }.gaugeStyle(.accessoryCircular) }
            else if family == .accessoryInline { Label("Ready: \(readyCount)",systemImage:"shippingbox.fill") }
            else { home }
        }.containerBackground(for:.widget) { Color(red:1,green:0.96,blue:0.98) }.widgetURL(URL(string:"petalworks://orders"))
    }
    var lock: some View { VStack(alignment:.leading,spacing:4) {
        if let o = order {
            Text(lx(o.status == 2 ? "Order ready" : "Packing order")).font(.headline)
            if o.status == 1, let s = o.began, let end = o.end {
                ProgressView(timerInterval:Date(timeIntervalSince1970:s)...Date(timeIntervalSince1970:end),countsDown:false).labelsHidden()
            } else { ProgressView(value:1) }
            Text(lx(Rk.all[o.r].title)).font(.caption)
        } else { Label(sweetFactoryName,systemImage:"building.2.fill"); Text(lx("Pack an order in your factory")).font(.caption) }
    } }
    var home: some View {
        VStack(alignment:.leading,spacing:family == .systemSmall ? 8 : 12) {
            Label(sweetFactoryName,systemImage:"building.2.fill").font(.caption.bold()).foregroundStyle(Color(red:0.48,green:0.25,blue:0.6))
            if family == .systemSmall {
                Text("\(e.v.orders.filter{$0.status == 2}.count)").font(.system(size:46,weight:.heavy,design:.rounded))
                Text(lx("Ready")).font(.headline)
                Text(lx("Open to deliver")).font(.caption)
            } else {
                HStack {
                    VStack(alignment:.leading,spacing:4) { Text(lx("While you were away")).font(.caption); Text("+\(nm(e.v.away))").font(.system(.largeTitle,design:.rounded,weight:.heavy)); Text(lx("factory coins")).font(.caption) }
                    Spacer()
                    VStack(spacing:0) { Text("🍬  🧁  🍬").font(.title); RoundedRectangle(cornerRadius:8).fill(Color.pink.opacity(0.3)).frame(width:116,height:20).overlay(Text("•  •  •  •  •").foregroundStyle(.white)) }
                }
                if family == .systemLarge {
                    Divider()
                    HStack { Text(lx("Packing queue")).font(.headline); Spacer(); Text("\(e.v.orders.filter{$0.status == 1 || $0.status == 2}.count)").bold() }
                    ForEach(Array(e.v.orders.filter{$0.status < 3}.sorted{$0.status > $1.status}.prefix(3))) { o in HStack { Text(Rk.all[o.r].glyph); Text(lx(Rk.all[o.r].title)).font(.caption); Spacer(); Text(lx(o.status == 2 ? "Ready" : o.status == 1 ? "Packing" : "On the board")).font(.caption) } }
                    Spacer(minLength:0)
                    Text(e.v.nextCost == Int.max ? lx("Fully upgraded") : lx("Next upgrade") + ": " + localizedFormat("%@ coins", nm(Double(e.v.nextCost)))).font(.caption.bold())
                }
            }
        }.foregroundStyle(Color(red:0.29,green:0.17,blue:0.37))
    }
}
@main struct Dm: Widget {
    var body: some WidgetConfiguration { StaticConfiguration(kind:"PetalGlazePeek",provider:Hk()) { Tu(e:$0).environment(\.locale, sweetFactoryLocale) }.configurationDisplayName(sweetFactoryName).description(lx("Your factory, ready at a glance.")).supportedFamilies([.systemSmall,.systemMedium,.systemLarge,.accessoryRectangular,.accessoryCircular,.accessoryInline]) }
}
