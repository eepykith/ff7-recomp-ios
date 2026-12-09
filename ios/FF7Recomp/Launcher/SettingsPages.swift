import SwiftUI

/// Settings › Saves: Steam Cloud.
struct SavesSettingsView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Form {
            SteamCloudSavesSection(cloud: model.cloud, steam: model.steam)
        }
        .navigationTitle("Saves")
    }
}

/// Settings › Achievements: Steam and RetroAchievements.
struct AchievementsSettingsView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Form {
            SteamAchievementsSection(steam: model.steam)
            RetroAchievementsSection(ra: model.ra)
        }
        .navigationTitle("Achievements")
    }
}
