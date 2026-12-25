import SwiftUI

/// The pieces of the home and welcome screens. They are the game's menu as Remastered draws it
/// (RemasterLook.swift), whatever the status panel's style is: a window in the player's own window
/// colours, the green key, and keys with a symbol on a slanted plate.

/// The main key: Play or Continue. One on a screen.
struct HomePlayKey: View {
    let title: String
    /// Something it waits for: it says so and can't be pressed.
    var waiting: String?
    let action: () -> Void
    @ScaledMetric(relativeTo: .title3) private var height: CGFloat = 54
    @State private var taps = 0

    var body: some View {
        Button { taps += 1; action() } label: {
            HStack(spacing: 10) {
                if let waiting {
                    ProgressView().tint(.white)
                    Text(waiting)
                } else {
                    Image(systemName: "play.fill").accessibilityHidden(true)
                    Text(title)
                }
            }
            .font(waiting == nil ? .title3.weight(.heavy) : .headline)
            .foregroundStyle(waiting == nil ? Remaster.rgb(0x04200F) : .white)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: height)
            .background { ground }
            .contentShape(Rectangle())
        }
        .buttonStyle(HomePress())
        .disabled(waiting != nil)
        .sensoryFeedback(.impact(weight: .medium), trigger: taps)
    }

    private var ground: some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return ZStack {
            if waiting == nil {
                shape.fill(LinearGradient(colors: [Remaster.rgb(0x8CF5BC), Remaster.rgb(0x2FBF77), Remaster.rgb(0x178A56)], startPoint: .top, endPoint: .bottom))
                SheenLight(every: 4.2, strength: 0.32)
                shape.fill(LinearGradient(stops: [.init(color: .white.opacity(0.36), location: 0), .init(color: .white.opacity(0.05), location: 0.48), .init(color: .clear, location: 0.49)], startPoint: .top, endPoint: .bottom))
                WindowFrame(corner: 14, width: 1.4, colors: [.white, Remaster.rgb(0xBFFFDD), Remaster.rgb(0x2C8C5E), Remaster.rgb(0xBFFFDD)])
            } else {
                shape.fill(Remaster.rgb(0x0F4A33))
                WindowFrame(corner: 14, width: 1, colors: WindowFrame.steel)
            }
        }
        .clipShape(shape)
    }
}

/// A pressed key goes in a little and darkens.
struct HomePress: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .brightness(configuration.isPressed ? -0.08 : 0)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

/// A way on from the home screen: its symbol on a slanted plate, its name, and how it stands.
struct HomeTile: View {
    let title: String, status: String, symbol: String
    let accent: UInt32
    var least: CGFloat = 64
    @Environment(\.isEnabled) private var enabled
    @Environment(\.dynamicTypeSize) private var type

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 13, style: .continuous)
        HStack(spacing: 0) {
            GeometryReader { g in
                let lean = min(g.size.height * 0.16, 11)
                ZStack {
                    Leaning(lean: lean, straightLeft: true)
                        .fill(LinearGradient(colors: [Remaster.mix(accent, 0xFFFFFF, 0.1), Remaster.mix(accent, 0x0A1026, 0.5)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    LeaningEdge(lean: lean).stroke(Remaster.mix(accent, 0xFFFFFF, 0.5), lineWidth: 1.25)
                    Image(systemName: symbol).font(.system(size: 20, weight: .semibold)).foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.45), radius: 1.5, y: 1)
                        .offset(x: -lean * 0.4)
                }
            }
            .frame(width: 48)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.headline).foregroundStyle(.white)
                Text(status).font(.footnote).foregroundStyle(Remaster.soft)
            }
            .lineLimit(type.isAccessibilitySize ? 3 : 1).minimumScaleFactor(0.75)
            .padding(.leading, 7).padding(.trailing, 6).padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: least)
        .fixedSize(horizontal: false, vertical: true)
        .background {
            shape.fill(LinearGradient(colors: [Remaster.mix(accent, 0x0A1026, 0.8).opacity(0.92), Remaster.rgb(0x0A1026).opacity(0.86)], startPoint: .leading, endPoint: .trailing))
        }
        .overlay {
            shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.32), .white.opacity(0.08)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
        }
        .clipShape(shape)
        .contentShape(shape)
        .opacity(enabled ? 1 : 0.5)
        .accessibilityElement(children: .combine)
    }
}

/// Something to know about: a newer version. In gold, over the tiles.
struct HomeNotice: View {
    let title: String, detail: String
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "arrow.down.circle.fill").font(.title2).foregroundStyle(Remaster.gold).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).foregroundStyle(.white)
                Text(detail).font(.footnote).foregroundStyle(Remaster.rgb(0xF3DFB2))
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(Remaster.gold).accessibilityHidden(true)
        }
        .padding(12)
        .background { RemasterGround(kind: .group, colors: [0xB87716, 0x6A3E08, 0x74460C, 0x321C03], corner: 13, frame: WindowFrame.gold) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

// ---- where the player is in the game ---------------------------------------------------------------

/// Where the player is, as a window of the game's: who is there, the place, time and gil, and the
/// key that goes on from here.
struct HomeGameWindow: View {
    /// nil: no save yet.
    let game: HomeGame?
    /// A low screen: the faces small beside the place.
    let low: Bool
    let waiting: String?
    /// Continue where the app was left, else Play.
    let play: () -> Void
    /// Start at the title screen instead (only where Continue is offered).
    let title: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: low ? 9 : 13) {
            if let game {
                if low {
                    HStack(spacing: 10) {
                        if !game.party.isEmpty { HomeFaces(party: game.party, height: 48).fixedSize(horizontal: true, vertical: false) }
                        VStack(alignment: .leading, spacing: 2) {
                            HomeWhen(resumes: game.resumes, date: game.date)
                            HomePlace(place: game.place, seconds: game.seconds, gil: game.gil, inLine: true)
                        }
                    }
                } else {
                    HomeWhen(resumes: game.resumes, date: game.date)
                    if !game.party.isEmpty { HomeParty(party: game.party) }
                    HomePlace(place: game.place, seconds: game.seconds, gil: game.gil, inLine: false)
                }
            } else {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Your story starts here").font(.title3.bold()).foregroundStyle(.white)
                    Text("Play opens the game's title screen: pick New Game.").font(.subheadline).foregroundStyle(Remaster.soft)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
            HomePlayKey(title: game?.resumes == true ? "Continue" : "Play", waiting: waiting, action: play)
            if game?.resumes == true, waiting == nil {
                Button(action: title) {
                    Text("Start at the title screen")
                        .font(.subheadline.weight(.semibold)).foregroundStyle(Remaster.soft)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(HomePress())
                .padding(.top, low ? -7 : -10).padding(.bottom, low ? -9 : -11)   // 44 to press, less to see
            }
        }
        .padding(low ? 11 : 14)
        .background { RemasterGround(corner: 18).shadow(color: .black.opacity(0.5), radius: 14, y: 6) }
    }
}

/// "Where you left off", or "Last save", and how long ago.
private struct HomeWhen: View {
    let resumes: Bool, date: Date
    var body: some View {
        TimelineView(.everyMinute) { _ in
            let ago = -date.timeIntervalSinceNow
            HStack(spacing: 6) {
                Image(systemName: resumes ? "bookmark.fill" : "sdcard.fill").foregroundStyle(Remaster.gold).accessibilityHidden(true)
                ViewThatFits(in: .horizontal) {
                    line(ago < 60 ? "just now" : date.formatted(.relative(presentation: .named)))
                    line(ago < 60 ? "now" : date.formatted(.relative(presentation: .named, unitsStyle: .narrow)))
                    line("")
                }
            }
        }
        .font(.footnote.weight(.semibold))
        .lineLimit(1)
        .accessibilityElement(children: .combine)
    }

    private func line(_ when: String) -> some View {
        HStack(spacing: 6) {
            Text(resumes ? "Where you left off" : "Last save").foregroundStyle(Remaster.label)
            if !when.isEmpty { Text(when).foregroundStyle(Remaster.soft) }
        }
    }
}

/// The place, with the time played and the gil as the game's menu has them.
private struct HomePlace: View {
    let place: String, seconds: Int, gil: Int?
    let inLine: Bool

    var body: some View {
        let layout = inLine ? AnyLayout(VStackLayout(alignment: .leading, spacing: 1)) : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        layout {
            Text(place.isEmpty ? "Your game" : place)
                .font(inLine ? .headline : .title3.bold()).foregroundStyle(.white)
                .lineLimit(inLine ? 1 : 2).minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, alignment: .leading)
            Group {
                if inLine {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 10) { time; money }
                        time
                    }
                } else {
                    VStack(alignment: .trailing, spacing: 0) { time; money }.fixedSize()
                }
            }
            .lineLimit(1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(place.isEmpty ? "Your game" : place), \(CompanionPanel.clock(seconds)) played" + (gil.map { ", \($0.formatted()) gil" } ?? "")))
    }

    private var time: some View {
        Text("\(Text(CompanionPanel.clock(seconds)).font(Self.figure))\(Text("  TIME").font(Self.tag).foregroundStyle(Remaster.label))").foregroundStyle(.white)
    }
    @ViewBuilder private var money: some View {
        if let gil {
            Text("\(Text(gil.formatted()).font(Self.figure).foregroundStyle(Remaster.gold))\(Text("  GIL").font(Self.tag).foregroundStyle(Remaster.label))")
        }
    }
    private static let figure = Font.subheadline.weight(.bold).width(.condensed).monospacedDigit()
    private static let tag = Font.caption2.weight(.heavy).width(.condensed)
}

/// The party side by side: each face over the name, level and HP. Three places, as in the game.
private struct HomeParty: View {
    let party: [HomeGame.Member]
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(party, id: \.id) { HomeMember(member: $0) }
            ForEach(party.count..<max(3, party.count), id: \.self) { _ in
                RoundedRectangle(cornerRadius: 11, style: .continuous).fill(.black.opacity(0.16))
                    .overlay { RoundedRectangle(cornerRadius: 11, style: .continuous).strokeBorder(.white.opacity(0.07), lineWidth: 1) }
                    .accessibilityHidden(true)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct HomeMember: View {
    let member: HomeGame.Member

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 11, style: .continuous)
        let part = Double(member.hp) / Double(max(member.mhp, 1))
        VStack(alignment: .leading, spacing: 5) {
            Color.clear
                .aspectRatio(1.36, contentMode: .fit)
                .overlay { HomeFace(member: member) }
                .clipped()
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [.clear, Remaster.ink.opacity(0.75)], startPoint: .top, endPoint: .bottom).frame(height: 26)
                }
            VStack(alignment: .leading, spacing: 4) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) { name; Spacer(minLength: 2); level }
                    VStack(alignment: .leading, spacing: 0) { name; level }
                }
                if member.mhp > 0 { RemasterGauge(fraction: part, colors: Remaster.hpBar(part), height: 5) }
            }
            .padding(.horizontal, 8).padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity)
        .background { shape.fill(Remaster.ink.opacity(0.55)) }
        .clipShape(shape)
        .overlay { shape.strokeBorder(LinearGradient(colors: [Remaster.light(member.id).opacity(0.9), .white.opacity(0.12)], startPoint: .top, endPoint: .bottom), lineWidth: 1.25) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(member.name), level \(member.lv), \(member.hp) of \(member.mhp) HP")
    }

    private var name: some View { Text(member.name).font(.subheadline.weight(.bold)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.7) }
    private var level: some View {
        Text("\(Text("LV ").font(.caption2.weight(.heavy).width(.condensed)).foregroundStyle(Remaster.label))\(Text("\(member.lv)").font(.subheadline.weight(.bold).width(.condensed)).foregroundStyle(.white))")
            .lineLimit(1).fixedSize()
    }
}

/// Only the faces, for a low screen.
private struct HomeFaces: View {
    let party: [HomeGame.Member]
    let height: CGFloat
    var body: some View {
        HStack(spacing: 4) {
            ForEach(party, id: \.id) { m in
                let shape = RoundedRectangle(cornerRadius: 9, style: .continuous)
                HomeFace(member: m).frame(width: height * 0.84, height: height).clipShape(shape)
                    .overlay { shape.strokeBorder(Remaster.light(m.id).opacity(0.85), lineWidth: 1.25) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Party: " + party.map { "\($0.name), level \($0.lv)" }.joined(separator: "; "))
    }
}

private struct HomeFace: View {
    let member: HomeGame.Member
    var body: some View {
        RemasterFace(member: .init(name: member.name, id: member.id, lv: member.lv, hp: member.hp), zoom: 1.06)
    }
}
