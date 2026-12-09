import SwiftUI

/// Settings › Saves › Steam Cloud saves: on or off, with the PC game or FF7Recomp only, Sync now.
struct SteamCloudSavesSection: View {
    @ObservedObject var cloud: SteamCloudSaves
    @ObservedObject var steam: SteamAchievements

    var body: some View {
        Section {
            // where first: switching sync on syncs at once
            Picker("Share with", selection: $cloud.withPC) {
                Text("The PC game too").tag(true)
                Text("FF7Recomp devices only").tag(false)
            }
            .disabled(cloud.busy)
            Toggle("Sync my saves with Steam Cloud", isOn: $cloud.enabled)
                .disabled(!steam.signedIn && !cloud.enabled)
            if cloud.enabled {
                if cloud.busy {
                    HStack { ProgressView(); Text("Syncing with Steam Cloud…").foregroundStyle(.secondary) }
                } else {
                    Button("Sync now") { cloud.syncNow() }
                        .disabled(!steam.signedIn)
                }
                if let last = cloud.last {
                    Text("Last sync \(last)").font(.footnote).foregroundStyle(.secondary)
                }
            }
        } header: {
            Text("Steam Cloud saves")
        } footer: {
            Text(steam.signedIn
                 ? "Your saves (Save 1 to Save 10) sync with FINAL FANTASY VII's Steam Cloud when FF7Recomp opens, before you play and when you leave the game, so you can go on where you left off on another device. The PC game too: the same save files as FINAL FANTASY VII on Steam, which picks them up the next time it starts. FF7Recomp devices only: a folder of their own in Steam Cloud, shared with FF7Recomp on Android; the PC game's saves are left alone. A save changed on both sides keeps the newer copy; a save about to be replaced is first copied to Files › FF7Recomp › Saves › Steam Cloud backups. Save states stay on this device. Needs the current FINAL FANTASY VII on Steam."
                 : "Sign in to Steam in Settings › Achievements to sync your saves with FINAL FANTASY VII's Steam Cloud.")
        }
    }
}
