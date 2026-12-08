import SwiftUI

/// The game's battle menu, as the snapshot's "bm" gives it (the core's
/// src/ffnx_port/battle_menu.cpp, read from the game's own memory, so mods that change
/// commands, spells, items or Limits show here as they changed them).
struct BattleMenuState: Decodable, Equatable {
    struct Command: Decodable, Equatable { var id = 0, c = 0, r = 0, n = "" }
    struct Entry: Decodable, Equatable { var n = "", c = "", g = 0, e = 0 }
    struct List: Decodable, Equatable {
        var cols = 1, col = 0, row = 0, top = 0, shown = 0
        var items: [Entry] = []
        /// The entry the game's cursor is on.
        var cursor: Int { (top + row) * max(1, cols) + col }
    }
    struct Target: Decodable, Equatable { var cur = 0, mode = 0, mask = 0 }

    /// The open window: -1 nobody choosing, 0 a target, 1 the commands, 2 Change, 3 Defend,
    /// 4 E.Skill, 5 Item, 6 Magic, 7 Summon, 0x18 Limit; others (slot reels, ...) are left to the pad.
    var st = -1
    /// The party slot choosing (0-2), or -1.
    var who = -1
    var cc: [Int] = [0, 0]
    var cmds: [Command] = []
    var list: List?
    var tgt: Target?
    var busy = 0

    var choosing: Bool { st >= 0 && who >= 0 }

    private enum CodingKeys: String, CodingKey { case st, who, cc, cmds, list, tgt, busy }
    init() {}
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        st = try c.decodeIfPresent(Int.self, forKey: .st) ?? -1
        who = try c.decodeIfPresent(Int.self, forKey: .who) ?? -1
        cc = try c.decodeIfPresent([Int].self, forKey: .cc) ?? [0, 0]
        cmds = try c.decodeIfPresent([Command].self, forKey: .cmds) ?? []
        list = try c.decodeIfPresent(List.self, forKey: .list)
        tgt = try c.decodeIfPresent(Target.self, forKey: .tgt)
        busy = try c.decodeIfPresent(Int.self, forKey: .busy) ?? 0
    }
}

/// Taps for the battle menu. None is a command of its own: the game thread presses the d-pad
/// toward what was tapped, a step at a time, then OK (ff7_bm_tap), so the game's menu and its
/// cursor stay the truth and the real pad keeps working.
enum BattleTap {
    static func command(column: Int, row: Int) { ff7_ios_battle_tap(1, Int32(column), Int32(row)) }
    static func change() { ff7_ios_battle_tap(2, 0, 0) }
    static func defend() { ff7_ios_battle_tap(3, 0, 0) }
    static func entry(_ index: Int, window: Int) { ff7_ios_battle_tap(4, Int32(index), Int32(window)) }
    static func target(actor: Int) { ff7_ios_battle_tap(5, Int32(actor), 0) }
    static func back() { ff7_ios_battle_tap(6, 0, 0) }
    /// The menu to another party member with full ATB: the engine presses Triangle once per
    /// member in between, waiting for the game to take each press.
    static func switchTo(slot: Int) { ff7_ios_battle_tap(8, Int32(slot), 0) }
}

/// The touch battle menu, in the status panel while a party member chooses: their commands
/// (with Change and Defend), then the open list (Magic, Summon, E.Skill, Item, Limit), then
/// the targets. The game's cursor is highlighted, however it got there.
struct BattleMenuView: View {
    let menu: BattleMenuState
    let party: [CompanionSnapshot.Member]
    let enemies: [CompanionSnapshot.Enemy]

    private static let cursorTint = Color(red: 1, green: 0.85, blue: 0.3).opacity(0.28)
    private static let grey = Color(red: 0.5, green: 0.56, blue: 0.69)

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(title).font(.system(size: 14, weight: .bold)).lineLimit(1)
                Spacer(minLength: 6)
                if menu.st != 1 && menu.st != 2 && menu.st != 3 {
                    Button { BattleTap.back() } label: {
                        Label("Back", systemImage: "chevron.backward")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 10).frame(minHeight: 30)
                            .ff7Window()
                    }
                    .buttonStyle(BattleButtonStyle())
                }
            }
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ff7Window(limit: menu.st == 0x18)
        .opacity(menu.busy == 1 ? 0.85 : 1)
    }

    private var title: String {
        let name = menu.who < party.count ? party[menu.who].name : ""
        switch menu.st {
        case 0: return "Target"
        case 4: return "\(name) · E.Skill"
        case 5: return "\(name) · Item"
        case 6: return "\(name) · Magic"
        case 7: return "\(name) · Summon"
        case 0x18: return "\(name) · Limit"
        default: return name
        }
    }

    @ViewBuilder
    private var content: some View {
        switch menu.st {
        case 1, 2, 3: commands
        case 0: targets
        default:
            if let list = menu.list { entries(list) } else { padOnly }
        }
    }

    // ---- commands ----------------------------------------------------------------------------

    private var commands: some View {
        let columns = max(1, (menu.cmds.map(\.c).max() ?? 0) + 1)
        let rows = max(1, (menu.cmds.map(\.r).max() ?? 0) + 1)
        // scrolls: on a short panel the Change and Defend row would otherwise fall off the end
        return ScrollView {
          VStack(spacing: 6) {
            HStack(alignment: .top, spacing: 6) {
                ForEach(0..<columns, id: \.self) { col in
                    VStack(spacing: 6) {
                        ForEach(0..<rows, id: \.self) { row in
                            if let cmd = menu.cmds.first(where: { $0.c == col && $0.r == row }) {
                                let on = menu.st == 1 && menu.cc.count == 2 && menu.cc[0] == col && menu.cc[1] == row
                                if cmd.id == Self.limitCommand || cmd.n == "Limit" {
                                    limitCell(cmd.n.isEmpty ? "Limit" : cmd.n, on: on) { BattleTap.command(column: col, row: row) }
                                } else {
                                    cell(cmd.n.isEmpty ? "?" : cmd.n, on: on) { BattleTap.command(column: col, row: row) }
                                }
                            } else {
                                Color.clear.frame(maxWidth: .infinity, minHeight: 40)
                            }
                        }
                    }
                }
            }
            HStack(spacing: 6) {
                cell("Change", on: menu.st == 2, small: true) { BattleTap.change() }
                cell("Defend", on: menu.st == 3, small: true) { BattleTap.defend() }
            }
          }
        }
    }

    // ---- lists -------------------------------------------------------------------------------

    private func entries(_ list: BattleMenuState.List) -> some View {
        let cols = max(1, min(list.cols, 3))
        let grid = Array(repeating: GridItem(.flexible(), spacing: 6), count: cols)
        let cursor = list.cursor
        return ScrollViewReader { proxy in
            ScrollView {
                LazyVGrid(columns: grid, spacing: 6) {
                    ForEach(list.items.indices, id: \.self) { i in
                        let e = list.items[i]
                        if e.n.isEmpty {
                            Color.clear.frame(height: 36).id(i)
                        } else {
                            Button { BattleTap.entry(i, window: menu.st) } label: {
                                HStack(spacing: 4) {
                                    Text(e.n).lineLimit(1).minimumScaleFactor(0.6)
                                    Spacer(minLength: 2)
                                    if !e.c.isEmpty {
                                        Text(menu.st == 5 ? "×\(e.c)" : e.c)
                                            .font(.system(size: 11, weight: .semibold).monospacedDigit())
                                            .foregroundStyle(CompanionPanel.soft)
                                    }
                                }
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(e.g == 1 ? Self.grey : .white)
                                .padding(.horizontal, 8)
                                .frame(maxWidth: .infinity, minHeight: 36)
                                .ff7Window(highlight: i == cursor ? Self.cursorTint : nil)
                            }
                            .buttonStyle(BattleButtonStyle())
                            .disabled(e.g == 1)
                            .id(i)
                        }
                    }
                }
            }
            .onAppear { proxy.scrollTo(cursor, anchor: .center) }
            .onChange(of: cursor) { withAnimation(.easeOut(duration: 0.15)) { proxy.scrollTo(cursor, anchor: .center) } }
        }
    }

    // ---- targets -----------------------------------------------------------------------------

    private var targets: some View {
        let t = menu.tgt ?? .init()
        let foes = enemies.filter { $0.hp > 0 }
        return ScrollView {
            VStack(spacing: 6) {
                if !foes.isEmpty {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                        ForEach(foes, id: \.slot) { e in
                            let actor = e.slot + 3
                            targetCell(e.name.isEmpty ? "#\(e.slot)" : e.name, actor: actor, t: t)
                        }
                    }
                }
                HStack(spacing: 6) {
                    ForEach(party.indices, id: \.self) { i in
                        targetCell(party[i].name, actor: i, t: t)
                    }
                }
                // a target covering a whole side (or everyone): the hand is already there
                cell("OK", on: false, small: true) { BattleTap.target(actor: t.cur) }
            }
        }
    }

    private func targetCell(_ name: String, actor: Int, t: BattleMenuState.Target) -> some View {
        let can = t.mask & (1 << actor) != 0
        // enemies (actors 4-9) red, the party blue, so the two sides read apart at a glance
        return cell(name, on: t.cur == actor, enabled: can, enemy: actor >= 4) { BattleTap.target(actor: actor) }
    }

    /// The Limit command (kernel command 0x14), which takes Attack's place when the gauge is full.
    private static let limitCommand = 0x14

    /// Limit as the game shows it ready: a pink window that pulses like its full gauge.
    private func limitCell(_ label: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 15, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(.white)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 40)
                .ff7Window(highlight: on ? Self.cursorTint : nil, limit: true)
                .overlay {
                    TimelineView(.animation) { ctx in
                        let t = ctx.date.timeIntervalSinceReferenceDate
                        let pulse = (sin(t * 2 * .pi * 1.2) + 1) / 2
                        RoundedRectangle(cornerRadius: 7)
                            .fill(Color(red: 1, green: 0.75, blue: 0.92).opacity(0.08 + 0.32 * pulse))
                    }
                    .allowsHitTesting(false)
                }
        }
        .buttonStyle(BattleButtonStyle())
    }

    private var padOnly: some View {
        Text("Choose this one with the pad")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(CompanionPanel.soft)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // ---- a button ----------------------------------------------------------------------------

    private func cell(_ label: String, on: Bool, small: Bool = false, enabled: Bool = true, enemy: Bool = false,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: small ? 13 : 15, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(enabled ? .white : Self.grey)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: small ? 34 : 40)
                .ff7Window(highlight: on ? Self.cursorTint : nil, enemy: enemy)
                .opacity(enabled ? 1 : 0.55)
        }
        .buttonStyle(BattleButtonStyle())
        .disabled(!enabled)
    }
}

private struct BattleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay {
                RoundedRectangle(cornerRadius: 7)
                    .fill(Color.white.opacity(configuration.isPressed ? 0.3 : 0))
            }
    }
}
