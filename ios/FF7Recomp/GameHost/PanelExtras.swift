import SwiftUI

/// The Extras tab (as FF7Recomp for Android's bottom screen, 1.1.0 and #71): the boosters as big
/// switches, a banner while a countdown runs, the save's counters and the date points.
struct PanelExtras: View {
    let state: CompanionSnapshot

    private static let gold = Color(red: 1, green: 0.82, blue: 0.29)
    private static let pink = Color(red: 1, green: 0.56, blue: 0.69)
    private static let label = Color(red: 0.78, green: 0.8, blue: 0.9)

    // the core's companion commands (companion.cpp): 1 speed, 4 random battles, 5 Battle+, 6 slow, 7 auto battle
    private enum Command: Int32 { case speed = 1, battles = 4, battlePlus = 5, slow = 6, autoBattle = 7 }

    @State private var skillsOpen = false
    @Environment(\.remastered) private var remastered

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if state.stats.countdown > 0 {
                    let cd = state.stats.countdown
                    HStack {
                        Text("Countdown")
                        Spacer()
                        Text(String(format: "%d:%02d left", cd / 60, cd % 60)).monospacedDigit()
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Self.gold)
                    .padding(.horizontal, 12).frame(minHeight: 34)
                    .ff7Window(highlight: Self.gold.opacity(0.2))
                    .padding(.bottom, 8)
                }
                switches
                    .padding(.bottom, 8)
                if remastered { RemasterCounters(stats: state.stats, keys: state.keys.count) } else {
                row("Battles fought", state.stats.battles.formatted())
                row("Escapes", state.stats.escapes.formatted())
                row("Enemies defeated", state.stats.kills.formatted())
                row("Chocobo races won", state.stats.races.formatted())
                row("Key items", "\(state.keys.count)")
                }
                if !state.love.isEmpty {
                    dates.padding(.top, 10)
                }
                enemySkills.padding(.top, 10)
            }
            .padding(10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scrollFade()
        .ff7Window()
        .disabled(state.ready != 1)
    }

    // ---- the boosters ------------------------------------------------------------------------

    private var switches: some View {
        let speed = max(1, state.speed)
        let items: [(String, String, Bool, Command)] = [
            ("Speed", speed > 1 ? "\(state.speedx.isEmpty ? "\(speed)" : state.speedx)×" : "OFF", speed > 1, .speed),
            ("Slow", state.slow > 0 ? Self.slowText(state.slow) : "OFF", state.slow > 0, .slow),
            ("No battles", state.noenc == 1 ? "ON" : "OFF", state.noenc == 1, .battles),
            ("Battle+", state.bplus == 1 ? "ON" : "OFF", state.bplus == 1, .battlePlus),
        ]
        let grid = { (stacked: Bool, tight: Bool) in
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                ForEach(items.indices, id: \.self) { i in
                    let (name, value, on, cmd) = items[i]
                    booster(name, value, on, cmd, stacked: stacked, tight: tight)
                }
            }
        }
        return VStack(spacing: 6) {
            if remastered {
                // all four alike, and the same on and off
                ViewThatFits(in: .horizontal) {
                    grid(false, false).frame(idealWidth: RemasterBooster.leastWidth * 2 + 6)
                    grid(true, false).frame(idealWidth: RemasterBooster.leastStacked * 2 + 6)
                    grid(true, true)
                }
            } else {
                grid(false, false)
            }
            autoBattle
        }
    }

    /// Auto battle's switch with its settings, in a shaded box so it's clear what they belong to.
    private var autoBattle: some View {
        let settings = state.stance != nil || state.items != nil
        let box = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return VStack(spacing: 6) {
            booster("Auto battle", state.auto == 1 ? "ON" : "OFF", state.auto == 1, .autoBattle)
            if let stance = state.stance { StanceKeys(party: stance, members: state.party.filter(\.hasOwnStance), on: state.auto == 1) }
            if let items = state.items { ItemKeys(chosen: items) }
        }
        .padding(settings ? 7 : 0)
        .background {
            if settings {
                box.fill(.black.opacity(0.32))
                box.strokeBorder(.white.opacity(0.18), lineWidth: 1)
            }
        }
    }

    private func booster(_ name: String, _ value: String, _ on: Bool, _ cmd: Command, stacked: Bool = false, tight: Bool = false) -> some View {
        Button { ff7_ios_companion_command(cmd.rawValue) } label: {
            if remastered { RemasterBooster(symbol: Self.symbol(cmd), name: name, value: value, on: on, stacked: stacked, tight: tight) } else { HStack(spacing: 6) {
                Text(name).font(.system(size: 13, weight: .semibold))
                Text(value).font(.system(size: 12, weight: .semibold)).foregroundStyle(on ? Self.gold : Self.label)
            }
            .foregroundStyle(on ? Self.gold : .white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, minHeight: 38)
            .ff7Window(.cell)
            .switchedOn(on)
            .contentShape(Rectangle()) }
        }
        .buttonStyle(PanelKeyStyle())
    }

    private static func symbol(_ c: Command) -> String {
        switch c {
        case .speed: "forward.fill"
        case .battles: "shield.slash.fill"
        case .battlePlus: "cross.fill"
        case .slow: "tortoise.fill"
        case .autoBattle: "bolt.badge.automatic.fill"
        }
    }

    private static func slowText(_ percent: Int) -> String {
        percent == 50 ? "½×" : percent == 25 ? "¼×" : "\(percent)%"
    }

    // ---- the counters ------------------------------------------------------------------------

    private func row(_ name: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(name).foregroundStyle(Self.label)
                Spacer()
                Text(value).foregroundStyle(.white).monospacedDigit()
            }
            .font(.system(size: 13, weight: .semibold))
            .padding(.vertical, 6)
            Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)
        }
    }

    // ---- Enemy Skills: how many are learned; a tap lists all 24 and where to learn them ----

    private var enemySkills: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { skillsOpen.toggle() }
            } label: {
                let known = EnemySkills.skills(in: state.esk.learnedAnywhere).count
                if remastered { RemasterFold(symbol: "eye.fill", title: "Enemy Skills", value: "\(known)/24", fraction: Double(known) / 24, open: skillsOpen) } else { HStack {
                    Text("Enemy Skills").font(.system(size: 13, weight: .bold)).foregroundStyle(Self.gold)
                    Spacer()
                    Text("\(known)/24")
                        .font(.system(size: 13, weight: .semibold)).monospacedDigit()
                    Image(systemName: skillsOpen ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .bold)).foregroundStyle(Self.label)
                }
                .padding(.vertical, 6)
                .contentShape(Rectangle()) }
            }
            .buttonStyle(PanelKeyStyle())
            .accessibilityHint(skillsOpen ? "Hides the list" : "Lists all 24 and where to learn them")
            if skillsOpen { PanelEnemySkills(esk: state.esk) }
        }
    }

    // ---- date points (#71): who Cloud is closest to; the highest goes on the Gold Saucer date ----

    private var dates: some View {
        let best = state.love.indices.max { state.love[$0].points < state.love[$1].points }
        let fallback = ["Aerith", "Tifa", "Yuffie", "Barret"]
        return VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Date points").font(.system(size: 13, weight: .bold)).foregroundStyle(Self.gold)
                Spacer()
                Text("highest = Gold Saucer date").font(.system(size: 10, weight: .semibold)).foregroundStyle(Self.label.opacity(0.7))
            }
            .padding(.bottom, 4)
            ForEach(state.love.indices, id: \.self) { i in
                let d = state.love[i]
                let lead = i == best && d.points > 0
                // the snapshot's order: Aerith, Tifa, Yuffie, Barret
                if remastered { RemasterDate(id: i < 4 ? [3, 2, 5, 1][i] : -1, name: d.name.isEmpty && i < fallback.count ? fallback[i] : d.name, points: d.points, lead: lead) } else { VStack(spacing: 0) {
                    HStack(spacing: 6) {
                        HStack(spacing: 4) {
                            if lead { Image(systemName: "heart.fill").font(.system(size: 11)) }
                            Text(d.name.isEmpty && i < fallback.count ? fallback[i] : d.name).lineLimit(1)
                        }
                        .foregroundStyle(lead ? Self.pink : Self.label)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        CompanionPanel.bar(Double(d.points) / 255, lead ? Self.pink : Color(red: 0.44, green: 0.56, blue: 0.82), height: 5)
                            .frame(maxWidth: .infinity)
                            .clipShape(Capsule())
                        Text("\(d.points)").foregroundStyle(.white).monospacedDigit()
                            .frame(minWidth: 30, alignment: .trailing)
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .padding(.vertical, 6)
                    Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)
                } }
            }
        }
    }
}
