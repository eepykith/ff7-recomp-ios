import SwiftUI

/// Settings › Achievements › Steam achievements › Achievements: FF7's Steam achievements as of the last sync,
/// the ones this account has ticked. Hidden ones keep their description until earned.
struct SteamAchievementsList: View {
    let steam: SteamAchievements
    @State private var items: [SteamAchievements.Item] = []

    var body: some View {
        List {
            if items.isEmpty {
                Text("Tap Sync now to get the list from Steam.").foregroundStyle(.secondary)
            } else {
                Section {
                    ForEach(items) { row($0) }
                } header: {
                    Text("\(items.filter(\.got).count) of \(items.count) on Steam")
                } footer: {
                    if items.allSatisfy({ $0.desc.isEmpty }) {
                        Text("Descriptions and pictures appear after the next sync.")
                    }
                }
            }
        }
        .navigationTitle("Steam Achievements")
        .onAppear { items = steam.items() }
    }

    private func row(_ a: SteamAchievements.Item) -> some View {
        let secret = a.hidden && !a.got && !a.waiting
        return HStack(alignment: .top, spacing: 12) {
            AsyncImage(url: a.icon) { img in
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
                    if a.got {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                    } else if a.waiting {
                        Image(systemName: "arrow.up.circle").foregroundStyle(.orange)
                    }
                }
                if secret {
                    Text("Hidden achievement").font(.footnote).italic().foregroundStyle(.secondary)
                } else if !a.desc.isEmpty {
                    Text(a.desc).font(.footnote).foregroundStyle(.secondary)
                }
                if a.waiting {
                    Text("Earned here, waiting to be sent").font(.caption).foregroundStyle(.orange)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(a.got ? "Unlocked" : a.waiting ? "Waiting to be sent" : "Locked")
    }
}
