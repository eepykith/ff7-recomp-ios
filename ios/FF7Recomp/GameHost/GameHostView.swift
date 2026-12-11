import AVFoundation
import GameController
import SwiftUI

/// Play surface. FF7MetalView presents a CAMetalLayer that FFNx draws into once the lifted game
/// is linked (FF7RecompBundled); without it the layer clears to a status color.
///
/// Direct touch (docs/direct-touch-plan.md): the picture is the whole screen and there is no
/// on-screen pad. GestureSurface takes every touch on it; the status panel, its buttons, the
/// guide and Quit are in the sheet (swipe up from the bottom edge), which slows the game almost
/// to a stop while it is open.
///
/// The Metal view is sized to the game's picture, 4:3 or 16:9 (PlayLayout, AspectMode): as
/// large as fits. When the
/// screen changes size (iPhone Duo folding, split screen) the view follows and FFNx resets its
/// swapchain to the new size (FF7_IOS_SURFACE_RESIZE).
///
/// Landscape only, on every device: the iPhone Duo open or shut and an iPad too. Where iOS
/// won't turn the window (an app that can be resized: the open Duo, an iPad), an upright window
/// gets the play view drawn on its side. Boots when the Metal layer is wider than tall.
struct GameHostView: View {
    let gameDir: String?

    @State private var status = "Starting…"
    @State private var showStatus = true
    @State private var booted = false
    @State private var confirmQuit = false
    /// Quit is sending the saves to Steam Cloud first.
    @State private var quitting = false
    /// true while the iPhone Duo's hinge is open or half open, false while shut; nil without a hinge.
    @State private var hingeOpen: Bool?
    @AppStorage("screenReflection") private var screenReflection = true
    @AppStorage("reflectionStrength") private var reflectionStrength = 1.5
    @AppStorage("screenGlow") private var screenGlow = false
    @AppStorage(GameOptions.Key.stretch) private var stretch = false
    @State private var companion = CompanionSnapshot.empty
    @State private var note: String?
    /// The achievement banner at the top of the picture: "Achievement unlocked" and its name.
    @State private var unlocked: (name: String, points: Int)?
    @Environment(\.scenePhase) private var scenePhase
    /// A call (or another app's alarm, Siri) has taken the audio.
    @State private var audioInterrupted = false
    /// The guide full screen over the paused game.
    @State private var guideFull = false
    /// The companion sheet is up (the game in slow motion).
    @State private var sheetOpen = false
    /// In battle: the battle tray is up (BattleTray.swift).
    @State private var trayUp = false
    /// The speed the game had when the sheet opened, given back when it closes.
    @State private var speedBeforeSheet = 1.0

    var body: some View {
        GeometryReader { safeGeo in
            // Landscape only. iOS turns the window for us on a phone; where the app can be resized
            // (the iPhone Duo open, an iPad) it ignores the lock, so an upright window gets the
            // play view drawn on its side (a quarter turn clockwise), touches and all.
            let screenSafe = safeGeo.safeAreaInsets
            let full = CGSize(width: safeGeo.size.width + screenSafe.leading + screenSafe.trailing,
                              height: safeGeo.size.height + screenSafe.top + screenSafe.bottom)
            let sideways = full.height > full.width
            let safe = sideways ? EdgeInsets(top: screenSafe.trailing, leading: screenSafe.top,
                                             bottom: screenSafe.leading, trailing: screenSafe.bottom) : screenSafe
            GeometryReader { geo in
                // Screen reflection: only an iPad, when the 16:9 picture leaves a band below it
                // (it then keeps to the top)
                let iPad = hingeOpen == nil && PlayOrientation.isNear4by3(geo.size)
                let reflect = screenReflection && iPad && !stretch
                    && PlayLayout.reflectsInLandscape(size: geo.size, aspect: AspectMode.playing.ratio)
                let layout = PlayLayout(size: geo.size, safe: safe, aspect: AspectMode.playing.ratio,
                                        pictureAtTop: reflect)
                ZStack(alignment: .topLeading) {
                    Color.black

                    // Settings › Display › Stretch to fill: the 16:9 picture widened to the whole
                    // screen on its side (no bars, no glow)
                    let fill = stretch && AspectMode.playing == .widescreen && !reflect
                    let glow = screenGlow && !reflect && !fill ? Self.glowScale(picture: layout.picture, in: geo.size) : 0
                    MetalSurfaceView(reflection: reflect, glowScale: glow)
                        .frame(width: layout.picture.width, height: layout.picture.height)
                        .scaleEffect(x: fill ? geo.size.width / max(layout.picture.width, 1) : 1,
                                     y: fill ? geo.size.height / max(layout.picture.height, 1) : 1)
                        .offset(x: fill ? (geo.size.width - layout.picture.width) / 2 : layout.picture.minX,
                                y: fill ? (geo.size.height - layout.picture.height) / 2 : layout.picture.minY)

                    // Screen glow: FF7MetalView draws a small, blurred and dimmed copy of the picture
                    // behind it, enlarged over the bars (nothing is laid over the game's layer, so it
                    // stays opaque and goes straight to the display)

                    if reflect {
                        // FF7MetalView draws the mirrored copy just below the picture, already blurred
                        // (a small copy, about 30 times a second); fade it here
                        let top = layout.picture.maxY
                        // strength 1 is the original look (1.5 is the default); lower values darken it toward nothing.
                        // Above 1 the top veil fades out by 1.5, then the bottom eases to half black by 2.
                        let base = 0.25
                        let strength = min(max(reflectionStrength, 0.1), 2.0)
                        let topVeil = strength <= 1 ? 1 - strength * (1 - base)
                                                    : base * max(0, 1.5 - strength) / 0.5
                        let bottomVeil = strength <= 1.5 ? 1.0 : 1 - (strength - 1.5)
                        LinearGradient(colors: [.black.opacity(topVeil), .black.opacity(bottomVeil)],
                                       startPoint: .top, endPoint: .bottom)
                            .frame(width: geo.size.width, height: max(0, geo.size.height - top))
                            .offset(x: 0, y: top)
                            .allowsHitTesting(false)
                    }

                    // every touch on the screen: the gestures (TouchGestures.swift)
                    GestureSurface { openSheet() }
                        .frame(width: geo.size.width, height: geo.size.height)

                    // where the sheet comes from, faintly
                    Capsule()
                        .fill(.white.opacity(sheetOpen ? 0 : 0.22))
                        .frame(width: 44, height: 4)
                        .position(x: geo.size.width / 2, y: geo.size.height - max(safe.bottom, 8) - 2)
                        .allowsHitTesting(false)

                    let top = max(layout.picture.minY, 0)
                    let bannerWidth = min(layout.picture.width, geo.size.width)
                    if showStatus {
                        Text(status)
                            .font(.caption.monospaced())
                            .foregroundStyle(.white)
                            .lineLimit(3)
                            .multilineTextAlignment(.center)
                            .padding(8)
                            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 8))
                            .frame(width: bannerWidth)
                            .offset(x: max(layout.picture.minX, 0), y: top + max(safe.top, 8))
                            .transition(.opacity)
                            .allowsHitTesting(false)
                    }

                    if let unlocked {
                        AchievementBanner(name: unlocked.name, points: unlocked.points)
                            .frame(width: bannerWidth)
                            .offset(x: max(layout.picture.minX, 0), y: top + max(safe.top, 10))
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .allowsHitTesting(false)
                    }

                    if trayUp && !sheetOpen {
                        // the battle tray: the whole width, from the top of the game's own battle
                        // windows (y 342 of 480) down, so it never covers the fighters, who the
                        // game keeps above those windows
                        let drawn = fill ? CGRect(origin: .zero, size: geo.size) : layout.picture
                        let top = drawn.minY + drawn.height * 342 / 480
                        let height = max(0, geo.size.height - top)
                        BattleTray(state: companion, onSheet: { openSheet() },
                                   inset: EdgeInsets(top: 0, leading: 0, bottom: safe.bottom * 0.5, trailing: 0))
                            .frame(width: geo.size.width, height: height)
                            .offset(x: 0, y: geo.size.height - height)
                            .transition(.move(edge: .bottom))
                    }

                    if sheetOpen {
                        CompanionSheet(state: companion, ownSpeed: speedBeforeSheet, note: note, onNote: { text in
                            withAnimation { note = text }
                            Task {
                                try? await Task.sleep(nanoseconds: 1_500_000_000)
                                withAnimation { if note == text { note = nil } }
                            }
                        }, onGuide: {
                            closeSheet()
                            guideFull = true
                        }, onQuit: {
                            confirmQuit = true
                        }, onClose: closeSheet)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .transition(.move(edge: .bottom))
                    }
                }
                .task(id: sheetOpen) {
                    // the panel's state, ten times a second while the sheet is up (twenty in
                    // battle, where the core refreshes it that often for the touch battle menu)
                    while sheetOpen && !Task.isCancelled {
                        let next = CompanionSnapshot.read()
                        if next != companion { companion = next }
                        try? await Task.sleep(nanoseconds: next.mode == "battle" ? 50_000_000 : 100_000_000)
                    }
                }
                .task {
                    // the battle tray: up while someone's ATB is full and their menu is open,
                    // down once the action is chosen (after a moment with nobody choosing, so it
                    // stays put when one turn hands over to the next). The panel's state twenty
                    // times a second in battle, four times outside it (to see one start).
                    var idleSince: Date?
                    while !Task.isCancelled {
                        let s = CompanionSnapshot.read()
                        let battle = s.mode == "battle"
                        let choosing = battle && s.bm.choosing
                        if choosing {
                            idleSince = nil
                            if battle && !sheetOpen && s != companion { companion = s }
                            if !trayUp { withAnimation(.spring(duration: 0.3)) { trayUp = true } }
                        } else if trayUp {
                            let since = idleSince ?? Date()
                            idleSince = since
                            if !battle || Date().timeIntervalSince(since) > 0.35 {
                                withAnimation(.easeIn(duration: 0.25)) { trayUp = false }
                                idleSince = nil
                            } else if !sheetOpen && s != companion { companion = s }
                        }
                        try? await Task.sleep(nanoseconds: battle ? 50_000_000 : 250_000_000)
                    }
                }
                .task {
                    // achievements unlocked while playing: a banner for each, a few seconds long
                    // (the first reading is where this session already is, so none repeats)
                    var seen: Int?
                    while !Task.isCancelled {
                        let s = CompanionSnapshot.read()
                        if let last = seen, s.achseq > last, !s.ach.isEmpty {
                            withAnimation(.spring(duration: 0.4)) { unlocked = (s.ach, s.achpts) }
                            Task {
                                try? await Task.sleep(nanoseconds: 4_000_000_000)
                                withAnimation(.easeIn(duration: 0.3)) { if unlocked?.name == s.ach { unlocked = nil } }
                            }
                        }
                        seen = max(seen ?? 0, s.achseq)
                        try? await Task.sleep(nanoseconds: 500_000_000)
                    }
                }
                .onAppear { PlayOrientation.lock() }
                .watchHinge { hingeOpen = $0 }
            }
            .ignoresSafeArea()
            .frame(width: sideways ? full.height : full.width, height: sideways ? full.width : full.height)
            .rotationEffect(.degrees(sideways ? 90 : 0))
            .frame(width: full.width, height: full.height)
            .ignoresSafeArea()
        }
        .background(Color.black)
        .overlay {
            if quitting {
                VStack(spacing: 12) {
                    ProgressView().tint(.white)
                    Text("Sending your saves to Steam Cloud…").foregroundStyle(.white)
                }
                .padding(24)
                .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .vertical)
        .fullScreenCover(isPresented: $guideFull) {
            GuideView { guideFull = false }
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
        .onChange(of: guideFull) { updatePause() }
        .confirmationDialog("Quit the game?", isPresented: $confirmQuit, titleVisibility: .visible) {
            Button("Quit", role: .destructive) { quit() }
        } message: {
            Text("FF7Recomp closes. Open it again to play. Progress since your last save is lost.")
        }
        .onAppear {
            EventLog.write("play view open \(EventLog.audioState())")
            PadInput.shared.startControllers()
        }
        .task { await bootWhenLandscape() }
        // Paused by another app's audio (a picture-in-picture video, music) while FF7Recomp is in
        // front: iOS sends nothing when that audio stops, so look once a second and take the
        // sound back once nothing else plays (a call still holds it: reclaiming fails then)
        .task(id: audioInterrupted) {
            while audioInterrupted, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard scenePhase == .active else { continue }
                let s = AVAudioSession.sharedInstance()
                if !s.isOtherAudioPlaying, !s.secondaryAudioShouldBeSilencedHint {
                    reclaimAudio(quiet: true)
                    updatePause()
                }
            }
        }
        #if DEBUG
        // FF7_TEST_INTERRUPT_AT=20: an audio interruption "began" 20 s in, with FF7Recomp in front
        // and nothing ended (another app's audio starting and stopping, as a PiP video does)
        .task {
            guard let at = Double(ProcessInfo.processInfo.environment["FF7_TEST_INTERRUPT_AT"] ?? "") else { return }
            try? await Task.sleep(for: .seconds(at))
            NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: AVAudioSession.sharedInstance(),
                                            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
        }
        // FF7_TEST_SAVESTATE=s20,l30,l40,s50: save (s) or load (l) a state that many seconds after
        // the play view opens (simulator tests of save states without the status panel's buttons)
        .task {
            let steps = (ProcessInfo.processInfo.environment["FF7_TEST_SAVESTATE"] ?? "").split(separator: ",")
            var last = 0.0
            for step in steps {
                guard let kind = step.first, let at = Double(step.dropFirst()) else { continue }
                try? await Task.sleep(for: .seconds(max(0, at - last)))
                last = at
                ff7_ios_companion_command(kind == "l" ? 3 : 2)
            }
        }
        // FF7_TEST_BANNER=25: the unlock banner 25 s in, held up (screenshots of the banner)
        .task {
            guard let at = Double(ProcessInfo.processInfo.environment["FF7_TEST_BANNER"] ?? "") else { return }
            try? await Task.sleep(for: .seconds(at))
            withAnimation(.spring(duration: 0.4)) { unlocked = ("First Blood", 5) }
        }
        #endif
        // Leaving the app, the app switcher, Control Center, a call: the game stops at its next
        // frame with its sound, and goes on where it was when FF7Recomp is back in front.
        .onChange(of: scenePhase) {
            EventLog.write("scene \(scenePhase)")
            if scenePhase == .active { reclaimAudio() }
            // the game is paused (it stops at its next frame): send its saves to Steam Cloud
            // while iOS gives the app a little time
            if scenePhase == .background, Self.savesSync {
                let id = UIApplication.shared.beginBackgroundTask(withName: "Saves sync")
                Task {
                    await Self.uploadSaves(seconds: 20)
                    UIApplication.shared.endBackgroundTask(id)
                }
            }
            #if DEBUG
            // FF7_TEST_SUSPEND_INTERRUPT=1: as an iPhone does when it suspends the app (locking it),
            // an audio interruption "began" with no "ended" (the simulator sends none)
            if scenePhase == .background, ProcessInfo.processInfo.environment["FF7_TEST_SUSPEND_INTERRUPT"] == "1" {
                NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: AVAudioSession.sharedInstance(),
                                                userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
            }
            #endif
            updatePause()
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { note in
            guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
            let reason = (note.userInfo?[AVAudioSessionInterruptionReasonKey] as? UInt).map { " reason=\($0)" } ?? ""
            let options = (note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt).map { " options=\($0)" } ?? ""
            EventLog.write("audio interruption \(type == .began ? "began" : "ended")\(reason)\(options)")
            audioInterrupted = type == .began
            updatePause()
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)) { note in
            let reason = (note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt) ?? 0
            EventLog.write("audio route change reason=\(reason) \(EventLog.audioState())")
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.silenceSecondaryAudioHintNotification)) { _ in
            EventLog.write("silence hint \(EventLog.audioState())")
        }
        .onDisappear {
            PadInput.shared.setTouchButtons(0)
            PadInput.shared.stopControllers()
            ff7_platform_set_paused(0)
            EngineBridge.shutdown()
            OrientationLock.set(.all)
        }
    }

    /// Back in front after an audio interruption with no "ended": iOS sends "began" when it
    /// shuts the audio session of an app it suspends (locking the phone, going home) and never
    /// the matching "ended", which left the game paused for good. As Apple advises, take the
    /// session back on returning to the foreground: during a real call that fails and the game
    /// stays paused until the call's own "ended"; otherwise the interruption is over.
    private func reclaimAudio(quiet: Bool = false) {
        guard audioInterrupted else { return }
        do {
            try AVAudioSession.sharedInstance().setActive(true)
            audioInterrupted = false
            EventLog.write("audio session back (no interruption ended came\(quiet ? "; the other audio stopped" : ""))")
        } catch {
            if !quiet { EventLog.write("audio session still taken: \(error.localizedDescription)") }
        }
    }

    private func updatePause() {
        // the full-screen guide pauses the game; the guide in the panel does not (the game is in view)
        let pause = scenePhase != .active || audioInterrupted || guideFull
        let was = ff7_platform_paused() != 0
        ff7_platform_set_paused(pause ? 1 : 0)
        if pause != was {
            EventLog.write("\(pause ? "paused" : "resumed") (scene \(scenePhase), call \(audioInterrupted), guide \(guideFull)) \(EventLog.audioState())")
        }
    }

    /// Up with the sheet: the game slows almost to a stop (GameSpeed.sheet), and the speed it
    /// had is kept for when the sheet closes.
    private func openSheet() {
        guard !sheetOpen else { return }
        PadInput.shared.setTouchButtons(0)
        companion = CompanionSnapshot.read()
        speedBeforeSheet = GameSpeed.current(companion)
        GameSpeed.set(GameSpeed.sheet)
        withAnimation(.spring(duration: 0.35)) { sheetOpen = true }
    }

    /// The sheet goes down and the game's speed comes back, unless the player changed the
    /// speed in the sheet (Speed or Slow): theirs stays.
    private func closeSheet() {
        guard sheetOpen else { return }
        GameSpeed.set(speedBeforeSheet, unless: GameSpeed.sheet)
        withAnimation(.spring(duration: 0.3)) { sheetOpen = false }
    }

    /// Ends the game: the lifted game boots once per process (its guest memory is fixed), so
    /// it cannot stop and start again inside the app, and leaving its thread running kept its
    /// sound playing. Closing the app stops it all; the next launch starts fresh.
    /// The game boots once per process, so Quit ends the process. Not with exit(): its cleanup
    /// destroys the renderer's globals while the game thread is still drawing (that aborted on
    /// quit, after a crash report in the engine log). The game is paused first (it stops at a
    /// frame boundary, sound off), the logs are flushed, and the process ends without cleanup.
    /// Quit: the game pauses, its saves go to Steam Cloud (when on; at most 15 s), then it ends.
    private func quit() {
        guard Self.savesSync else { Self.quitGame(); return }
        quitting = true
        ff7_platform_set_paused(1)
        Task {
            _ = ff7_platform_wait_parked(500)
            await Self.uploadSaves(seconds: 15)
            Self.quitGame()
        }
    }

    /// Steam Cloud saves are on.
    private static var savesSync: Bool {
        SteamCloudSaves.current?.active == true
    }

    /// Sends the saves to Steam Cloud within `seconds`.
    private static func uploadSaves(seconds: Double) async {
        await SteamCloudSaves.atMost(seconds) {
            await SteamCloudSaves.current?.uploadBeforeLeaving(seconds: seconds)
        }
    }

    static func quitGame() {
        PadInput.shared.stopControllers()
        ff7_platform_set_paused(1)
        _ = ff7_platform_wait_parked(500)
        EngineBridge.shutdown()
        EventLog.write("quit")
        fflush(nil)
        usleep(100_000)     // the engine log's writer thread and the event log's queue drain
        _exit(0)
    }

    /// Waits (up to 3 s) for the Metal layer to report a landscape size, then boots once.
    private func bootWhenLandscape() async {
        guard !booted else { return }
        for _ in 0..<60 {
            var w: Int32 = 0, h: Int32 = 0
            _ = ff7_platform_window(&w, &h)
            if w > h && w > 0 { break }
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
        booted = true
        let probe = EngineBridge.probe(width: 1920, height: 1080, fps: 60)
        let result = EngineBridge.boot(gameDir: gameDir)
        status = result.message.isEmpty ? probe.message : result.message
        if result.booted {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            withAnimation { showStatus = false }
        }
    }
}

private extension GameHostView {
    /// How much the picture must grow about its centre to cover the whole screen; 0 when there are no bars.
    static func glowScale(picture: CGRect, in size: CGSize) -> CGFloat {
        guard picture.width > 1, picture.height > 1 else { return 0 }
        let bars = max(picture.minX, size.width - picture.maxX, picture.minY, size.height - picture.maxY)
        guard bars > 2 else { return 0 }
        // grow from the 4:3 middle, so movies and pictures the game keeps at 4:3
        // in widescreen (with their own black sides) still spread colour, not black
        let w = min(picture.width, picture.height * 4 / 3)
        let h = min(picture.height, picture.width * 3 / 4)
        let s = max(2 * picture.midX / w, 2 * (size.width - picture.midX) / w,
                    2 * picture.midY / h, 2 * (size.height - picture.midY) / h)
        return s * 1.02
    }
}

private struct MetalSurfaceView: UIViewRepresentable {
    var reflection = false
    var glowScale: CGFloat = 0

    func makeUIView(context: Context) -> FF7MetalView {
        FF7MetalView(frame: .zero)
    }

    func updateUIView(_ uiView: FF7MetalView, context: Context) {
        uiView.reflection = reflection
        uiView.glowScale = glowScale
    }
}

/// "Achievement unlocked", shown over the top of the picture for a few seconds.
private struct AchievementBanner: View {
    let name: String
    let points: Int

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "trophy.fill")
                .font(.title3)
                .foregroundStyle(Color(red: 1, green: 0.82, blue: 0.3))
            VStack(alignment: .leading, spacing: 1) {
                Text("Achievement unlocked")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.7))
                Text(name)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
            }
            if points > 0 {
                Text("\(points)")
                    .font(.caption.weight(.bold).monospacedDigit())
                    .foregroundStyle(.black)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Color(red: 1, green: 0.82, blue: 0.3), in: Capsule())
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 9)
        .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.15)))
        .accessibilityElement(children: .combine)
    }
}
