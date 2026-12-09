import SwiftUI

/// Settings › Achievements › RetroAchievements: sign in to your own account (Casual only), how much of the set
/// runs in this port, what is waiting to be sent, sign out.
struct RetroAchievementsSection: View {
    @ObservedObject var ra: RetroAchievements
    @State private var userName = ""
    @State private var password = ""
    @State private var confirmSignOut = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Section {
            if let user = ra.user {
                LabeledContent("Account", value: user)
                if let summary = ra.summary {
                    NavigationLink { RetroAchievementsList(files: ra.files) } label: {
                        LabeledContent("Can unlock here", value: summary)
                    }
                }
                if ra.waiting > 0 {
                    LabeledContent("Waiting to be sent", value: "\(ra.waiting)")
                }
                if case .working(let text) = ra.phase {
                    HStack { ProgressView(); Text(text).foregroundStyle(.secondary) }
                } else {
                    Button("Update now") { Task { await ra.prepare() } }
                }
                Button("Sign out of RetroAchievements", role: .destructive) { confirmSignOut = true }
            } else if case .working(let text) = ra.phase {
                HStack { ProgressView(); Text(text).foregroundStyle(.secondary) }
            } else {
                TextField("Username", text: $userName)
                    .textContentType(.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Password", text: $password)
                    .textContentType(.password)
                Button("Sign In") {
                    ra.signIn(user: userName, password: password)
                    password = ""
                }
                .disabled(userName.trimmingCharacters(in: .whitespaces).isEmpty || password.isEmpty)
            }
            if let error = ra.error {
                Text(error).font(.footnote).foregroundStyle(.orange)
            }
        } header: {
            Text("RetroAchievements")
        } footer: {
            Text(ra.signedIn
                 ? "FINAL FANTASY VII's RetroAchievements set (the PlayStation one) is downloaded each time the game starts. An achievement can unlock here only when everything it checks is something this port tracks; the rest wait for later versions. Unlocks are Casual, never Hardcore, and are sent as you play; without internet they wait on this \(Device.name)."
                 : "Off until you sign in with your own retroachievements.org account. Only RetroAchievements' sign-in token is kept on this \(Device.name), never your password. Unlocks count as Casual, as RetroAchievements allows for recompiled games.")
        }
        .confirmationDialog("Sign out of RetroAchievements?", isPresented: $confirmSignOut, titleVisibility: .visible) {
            Button("Sign out", role: .destructive) { ra.signOut() }
        } message: {
            Text("The game goes back to its own offline achievements from the next start. Unlocks still waiting are sent after you sign in again.")
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active { ra.refreshCounts() }
        }
    }
}
