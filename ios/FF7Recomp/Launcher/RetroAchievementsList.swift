import SwiftUI

/// Settings › Achievements › RetroAchievements › Achievements: the set as downloaded at the last start, the
/// ones this port can unlock first (yours ticked), then the ones it can't yet.
struct RetroAchievementsList: View {
    let files: RAFiles
    @State private var runnable: [RAFiles.Achievement] = []
    @State private var later: [RAFiles.Achievement] = []
    @State private var unlocked: Set<Int64> = []
    @State private var showLater = false

    var body: some View {
        List {
            if runnable.isEmpty {
                Text("Start the game once while signed in to download the set.")
                    .foregroundStyle(.secondary)
            } else {
                Section {
                    ForEach(runnable) { row($0, available: true) }
                } header: {
                    Text("Can unlock here · \(runnable.filter { unlocked.contains($0.id) }.count) of \(runnable.count) yours")
                } footer: {
                    Text("\(points(runnable, mine: true)) of \(points(runnable, mine: false)) points")
                }
                if !later.isEmpty {
                    Section {
                        DisclosureGroup("\(later.count) more, not in this port yet", isExpanded: $showLater) {
                            ForEach(later) { row($0, available: false) }
                        }
                    } footer: {
                        Text("These check something this port doesn't track yet. They become available as later versions add it.")
                    }
                }
            }
        }
        .navigationTitle("Achievements")
        .onAppear(perform: load)
    }

    private func load() {
        runnable = files.achievements("ra-set.txt")
        let ids = Set(runnable.map(\.id))
        later = files.achievements("ra-all.txt").filter { !ids.contains($0.id) }
        unlocked = files.unlocked()
    }

    private func points(_ list: [RAFiles.Achievement], mine: Bool) -> Int {
        list.filter { !mine || unlocked.contains($0.id) }.reduce(0) { $0 + $1.points }
    }

    private func row(_ a: RAFiles.Achievement, available: Bool) -> some View {
        let done = unlocked.contains(a.id)
        return HStack(alignment: .top, spacing: 12) {
            AsyncImage(url: URL(string: "https://media.retroachievements.org/Badge/\(a.badge)\(done ? "" : "_lock").png")) { img in
                img.resizable()
            } placeholder: {
                RoundedRectangle(cornerRadius: 6).fill(.quaternary)
            }
            .frame(width: 44, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline) {
                    Text(a.title).font(.body.weight(.semibold))
                    Spacer(minLength: 6)
                    Text("\(a.points)").font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
                    if done { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) }
                }
                Text(a.description).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .opacity(available ? 1 : 0.6)
        .accessibilityElement(children: .combine)
        .accessibilityValue(done ? "Unlocked" : "Locked")
    }
}
