import AVFoundation
import GameController
import SwiftUI

/// Play surface. FF7MetalView presents a CAMetalLayer that FFNx draws into once the lifted game
/// is linked (FF7RecompBundled); without it the layer clears to a status color.
///
/// The Metal view is sized to the game's picture, 4:3 or 16:9 (PlayLayout, AspectMode), with
/// the on-screen pad in the columns beside it. When the screen changes size (iPhone Duo folding, split screen) the view
/// follows and FFNx resets its swapchain to the new size (FF7_IOS_SURFACE_RESIZE).
///
/// Landscape only on phone-shaped screens. The iPhone Duo may also turn upright while its hinge
/// is open or half open (the hinge status, iOS 27.1), with the picture on top and the pad below;
/// shut, it goes back to landscape on the outer screen. Without a hinge, a large screen near 4:3
/// (an iPad) may turn upright too.
/// Boots when the Metal layer is wider than tall, which the 4:3 picture is either way.
struct GameHostView: View {
    let gameDir: String?

    @State private var status = "Starting…"
    @State private var showStatus = true
    @State private var booted = false
    @State private var confirmQuit = false
    @State private var reporting = false
    /// Quit is sending the saves to Steam Cloud first.
    @State private var quitting = false
    /// The game runs on, still on screen (the scene is inactive), until the resume state is
    /// taken at its next frame (ResumeState); at most half a second.
    @State private var resumeHold = false
    @State private var lastResumeSave = Date.distantPast
    /// Picking up where the player left off: the cover over the way there (ResumeCover).
    @State private var resumeCover = ResumeState.launching
    /// true while the iPhone Duo's hinge is open or half open, false while shut; nil without a hinge.
    @State private var hingeOpen: Bool?
    @AppStorage("screenReflection") private var screenReflection = true
    @AppStorage("reflectionStrength") private var reflectionStrength = 1.5
    @AppStorage("screenGlow") private var screenGlow = false
    @AppStorage(GameOptions.Key.stretch) private var stretch = false
    @AppStorage(GameOptions.Key.sideBySide) private var sideBySide = false
    @AppStorage(GameOptions.Key.swapSides) private var swapSides = false
    @State private var controller = Self.hasGamepad()
    @AppStorage(TouchPadMode.key) private var touchPadMode = TouchPadMode.auto
    @State private var companion = CompanionSnapshot.empty
    @State private var note: String?
    /// The achievement banner at the top of the picture: "Achievement unlocked" and its name.
    @State private var unlocked: (name: String, points: Int)?
    /// The Enemy Skill note at the start of a battle (EnemySkills.swift).
    @State private var eskillNote: String?
    /// The game's window colours, for the banners: `companion` has them only while a panel or a tray reads it.
    @State private var windowColors: [UInt32] = []
    @AppStorage(EnemySkills.alertsKey) private var eskillAlerts = true
    @Environment(\.scenePhase) private var scenePhase
    /// In front or not, for the pause: the scene phase, put right when it misses the way back.
    @State private var front = FrontWatch()
    /// Not active for a second or more: a touch on the game says it is in front after all.
    @State private var touchResumes = false
    /// A call (or another app's alarm, Siri) has taken the audio.
    @State private var audioInterrupted = false
    /// The guide in the status panel's place (upright on the iPhone Duo).
    @State private var guideInPanel = false
    /// The guide full screen over the paused game (no status panel on this screen).
    @State private var guideFull = false
    /// Settings › Status panel › Battle tray (BattleTray.swift).
    @AppStorage(GameOptions.Key.battleTray) private var battleTray = true
    /// In battle: the battle tray is up.
    @State private var trayUp = false
    /// A battle is on, for the Run button in Single Screen Mode.
    @State private var inBattle = false
    /// Its handle put it away for this turn; back on the next one.
    @State private var trayHidden = false
    /// ... which turn that is. Kept here, as folding the iPhone Duo starts the tray's task anew.
    @State private var trayAwayFor = TrayPutAway()
    /// Settings › Single Screen Mode › Battle tray › Minimal between turns.
    @AppStorage(GameOptions.Key.battleMinimal) private var battleMinimal = false
    /// With it, nobody is choosing and the tray is down: the bare battle and the party's small status.
    @State private var trayQuiet = false
    /// A Limit's slot reels are running.
    @State private var reels = ReelsWatch()
    /// Settings › Game screen: what lies over the picture, for each way to play (ScreenParts), and
    /// the switches it follows where nothing was chosen.
    @AppStorage(ScreenParts.key) private var screenParts = ""
    @AppStorage(GameOptions.Key.panelMinimal) private var panelMinimal = false
    @AppStorage(GameOptions.Key.battleHud) private var battleHud = true
    private var parts: ScreenParts { ScreenParts(screenParts, minimal: panelMinimal, enemyHP: battleHud) }
    /// The tab the panel is on, and whether someone is choosing (kept through the short gaps
    /// between two windows, TrayTurns): the game's own windows can be off only while it has the same.
    @AppStorage(PanelTab.key) private var panelTab = PanelTab.auto
    @State private var panelChoosing = false
    /// The player's pad (TouchPadView): the party's status under a small picture keeps clear of it.
    @AppStorage(PadSettings.shownKey) private var padHiddenList = ""
    @AppStorage(PadSettings.layoutKey) private var padLayoutJSON = ""
    /// Settings › Single Screen Mode › Side tray, and which edge it opens from.
    @AppStorage(GameOptions.Key.sideTray) private var sideTrayOn = true
    @AppStorage(GameOptions.Key.sideTrayRight) private var sideTrayRight = false
    /// Its handle, or a round button the player puts anywhere.
    @AppStorage(GameOptions.Key.sideTrayOpener) private var sideTrayOpener = SideTrayOpener.handle
    /// Settings › Game screen › Single Screen Mode › Enemy names and HP › All battle long.
    @AppStorage(GameOptions.Key.battleHudAlways) private var battleHudAlways = false
    /// The side tray is out, swiped in from its edge (BattleTray.swift).
    @State private var sideTray = false
    /// The story is in a stretch with things that can be missed: the side tray's handle glows.
    @State private var missablesHere = false
    @AppStorage(Missables.enabledKey) private var missablesOn = true
    /// Settings › Status panel › Panel style (RefinedLook.swift).
    @AppStorage(PanelLook.key) private var panelStyle = PanelLook.standard
    /// TV mode: a TV is connected; the game plays there and this screen keeps the panel and pad.
    @ObservedObject private var tv = TVScreen.shared

    var body: some View {
        GeometryReader { safeGeo in
            let safe = safeGeo.safeAreaInsets
            GeometryReader { geo in
                // Screen reflection: the iPhone Duo upright with its hinge open; an iPad upright,
                // or in landscape when the picture leaves a band below it (it then keeps to the top)
                let iPad = hingeOpen == nil && PlayOrientation.allowsPortrait(geo.size, hingeOpen: nil)
                let side = GameOptions.panelSide(sideBySide: sideBySide, swap: swapSides)
                let onTV = tv.connected
                let reflectBelow = screenReflection && iPad && !stretch && side == nil && !onTV   // Stretch to fill and Side by side win
                    && PlayLayout.reflectsInLandscape(size: geo.size, aspect: AspectMode.playing.ratio)
                let layout = PlayLayout(size: geo.size, safe: safe,
                                        padHidden: touchPadMode.hidesPad(controller: controller),
                                        aspect: AspectMode.playing.ratio,
                                        pictureAtTop: reflectBelow, fold: !iPad, sideBySide: side, tv: onTV)
                let beside = layout.panelSide != nil
                let parts = parts
                let way: PlayWay = onTV ? .tv : layout.panel == nil ? .single : beside ? .beside : .upright
                let single = way == .single && geo.size.width > geo.size.height
                // the battle tray: landscape with no status panel on screen, and no controller
                let trayAllowed = battleTray && layout.panel == nil && !controller && geo.size.width > geo.size.height
                let trayShown = trayAllowed && trayUp && !trayHidden
                // Minimal between turns: the game's own battle windows are left off the picture, and
                // while nobody is choosing the party's small status is all there is. Put away with
                // the bar, the tray gives back the pad and the game's windows, as without it
                let minimal = trayAllowed && battleMinimal
                let quietShown = minimal && trayQuiet && !trayHidden && !trayShown
                // put away in a battle: a small tab stays at the bottom to bring it back
                let trayAway = trayAllowed && trayHidden && (trayUp || trayQuiet)
                // the game's own battle windows switched off: the same with the status panel, for as
                // long as it shows what they do
                let panelHides = layout.panel != nil && !parts.shows(.windows, way)
                    && PanelWindows.hidden(tab: panelTab, guideOpen: guideInPanel, choosing: panelChoosing)
                // over the picture: the enemies' HP, and in the place of those windows the party's
                // small status, on the TV when the picture is there; none over the slot reels and
                // the like
                let enemiesShown = parts.shows(.enemies, way), partyShown = panelHides && parts.shows(.party, way)
                let huds = layout.panel != nil && (enemiesShown || partyShown) && companion.mode == "battle" && !companion.bm.needsPad
                    ? BattleHuds(state: companion, enemies: enemiesShown, party: partyShown) : nil
                // Enemy HP all battle long: landscape, no status panel on screen; a controller or
                // the battle tray off doesn't hide it
                let hudAlways = enemiesShown && battleHudAlways && layout.panel == nil && geo.size.width > geo.size.height
                // the side tray: landscape with no status panel or deck on screen
                let sideTrayAllowed = sideTrayOn && layout.panel == nil && layout.deck == nil && geo.size.width > geo.size.height
                // slot reels in Single Screen Mode: the whole screen is OK, in place of the pad
                let reelsTap = single && !controller && reels.up && !(sideTrayAllowed && sideTray)
                ZStack(alignment: .topLeading) {
                    Color.black

                    let reflect = !onTV && (reflectBelow
                        || (screenReflection && (hingeOpen == true || iPad) && layout.panel != nil && !beside))
                    // Settings › Display › Stretch to fill: the 16:9 picture widened to the whole
                    // screen on its side (no bars, no glow)
                    let fill = stretch && AspectMode.playing == .widescreen && layout.panel == nil && !reflect
                    // upright with the status panel: the picture keeps the top half and is widened
                    // to the screen's edges (4:3 leaves narrow side bars there otherwise)
                    let fillWidth = stretch && layout.panel != nil && !beside && layout.picture.width < geo.size.width
                    let glow = screenGlow && !reflect && !fill && !fillWidth && !beside ? Self.glowScale(picture: layout.picture, in: geo.size) : 0
                    if onTV && TVScreen.pretend, let panel = layout.panel {
                        // -FF7TVMode with no TV: the game still needs somewhere to draw; a speck behind the panel
                        MetalSurfaceView()
                            .frame(width: 8, height: 6)
                            .offset(x: panel.minX + 20, y: panel.minY + 20)
                    }
                    if !onTV {      // on the TV instead (TVRootView)
                        MetalSurfaceView(reflection: reflect, glowScale: glow)
                            .frame(width: layout.picture.width, height: layout.picture.height)
                            .scaleEffect(x: fill || fillWidth ? geo.size.width / max(layout.picture.width, 1) : 1,
                                         y: fill ? geo.size.height / max(layout.picture.height, 1) : 1)
                            .offset(x: fill || fillWidth ? (geo.size.width - layout.picture.width) / 2 : layout.picture.minX,
                                    y: fill ? (geo.size.height - layout.picture.height) / 2 : layout.picture.minY)
                    }
                    // the starting status over the picture, or over the panel's top with the picture
                    // on the TV; the achievement and Enemy Skill banners go to the TV with the picture
                    // (TVRootView)
                    let bannersOnTV = onTV && !TVScreen.pretend
                    let banners = onTV ? (layout.panel ?? layout.picture) : layout.picture

                    // Screen glow: FF7MetalView draws a small, blurred and dimmed copy of the picture
                    // behind it, enlarged over the bars (nothing is laid over the game's layer, so it
                    // stays opaque and goes straight to the display)

                    if reflect {
                        // FF7MetalView draws the mirrored copy just below the picture, already blurred
                        // (a small copy, about 30 times a second); fade it here
                        let top = layout.picture.maxY
                        let light = touchPadMode.hidesPad(controller: controller)
                        ZStack {
                            // strength 1 is the original look (1.5 is the default); lower values darken it toward nothing.
                            // Above 1 the top veil fades out by 1.5, then the bottom eases to half black by 2.
                            let base = light ? 0.25 : 0.45
                            let strength = min(max(reflectionStrength, 0.1), 2.0)
                            let topVeil = strength <= 1 ? 1 - strength * (1 - base)
                                                        : base * max(0, 1.5 - strength) / 0.5
                            let bottomVeil = strength <= 1.5 ? 1.0 : 1 - (strength - 1.5)
                            LinearGradient(colors: [.black.opacity(topVeil), .black.opacity(bottomVeil)],
                                           startPoint: .top, endPoint: .bottom)
                        }
                        .frame(width: geo.size.width, height: max(0, geo.size.height - top))
                        .offset(x: 0, y: top)
                        .allowsHitTesting(false)
                    }

                    if showStatus {
                        Text(status)
                            .font(.caption.monospaced())
                            .foregroundStyle(.white)
                            .lineLimit(3)
                            .multilineTextAlignment(.center)
                            .padding(8)
                            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 8))
                            .frame(width: banners.width)
                            .offset(x: banners.minX, y: banners.minY + 8)
                            .transition(.opacity)
                            .zIndex(10)   // over the panel, where they sit with the picture on the TV
                    }

                    if let eskillNote, !bannersOnTV, parts.shows(.skills, way), unlocked == nil || !parts.shows(.awards, way) {
                        ESkillBanner(text: eskillNote)
                            .frame(width: banners.width)
                            .offset(x: banners.minX, y: banners.minY + 10)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .allowsHitTesting(false)
                            .zIndex(10)
                    }

                    if let unlocked, !bannersOnTV, parts.shows(.awards, way) {
                        AchievementBanner(name: unlocked.name, points: unlocked.points)
                            .frame(width: banners.width)
                            .offset(x: banners.minX, y: banners.minY + 10)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .allowsHitTesting(false)
                            .zIndex(10)
                    }

                    if let panel = layout.panel, guideInPanel {
                        GuideView(compact: true, reserveTrailing: layout.panelReservesQuit ? 86 * layout.scale : 0) { guideInPanel = false }
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .frame(width: panel.width, height: panel.height)
                            .offset(x: panel.minX, y: panel.minY)
                    } else if let panel = layout.panel {
                        CompanionPanel(state: companion, reserveTrailing: layout.panelReservesQuit ? 88 * layout.scale : 0,
                                       reserveOutside: layout.panelSide == .right)   // pad hidden: quit and the guide button sit on the panel
                            .frame(width: panel.width, height: panel.height)
                            .overlay(alignment: .bottom) {
                                if let note {
                                    Text(note)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(Color(red: 1, green: 0.88, blue: 0.38))
                                        .padding(.horizontal, 10).padding(.vertical, 4)
                                        .background(.black.opacity(0.7), in: Capsule())
                                        .padding(.bottom, 6)
                                        .transition(.opacity)
                                }
                            }
                            .offset(x: panel.minX, y: panel.minY)
                    }
                    if let deck = layout.deck {
                        CompanionDeck(state: companion, columns: layout.deckColumns) { text in
                            withAnimation { note = text }
                            Task {
                                try? await Task.sleep(nanoseconds: 1_500_000_000)
                                withAnimation { if note == text { note = nil } }
                            }
                        }
                        .frame(width: deck.width, height: deck.height)
                        .offset(x: deck.minX, y: deck.minY)
                    }

                    // with the battle tray up, the side tray and its edge stop just above it
                    let trayTop = (fill ? 0 : layout.picture.minY) + (fill ? geo.size.height : layout.picture.height) * 342 / 480
                    let sideTrayHeight = trayShown ? max(0, trayTop - 4) : geo.size.height
                    let sideInset = sideTrayRight ? safe.trailing : safe.leading
                    let inward: CGFloat = sideTrayRight ? -1 : 1     // the way a pull opens it
                    if sideTrayAllowed && !sideTray && !reelsTap {
                        // a thin strip along its edge: a swipe in from it opens the side tray. Under
                        // the pad, quit and the guide, so their buttons there still take their touches
                        Color.clear
                            .frame(width: sideInset + 16, height: sideTrayHeight)
                            .contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 10).onEnded {
                                let pull = $0.translation.width * inward
                                if pull > 30 && pull > abs($0.translation.height) { openSideTray() }
                            })
                            .offset(x: sideTrayRight ? geo.size.width - sideInset - 16 : 0)
                    }

                    // the game's box with a move's name, which the buttons at the top keep clear of
                    let nameBox = single && (inBattle || trayShown || quietShown || reelsTap)
                        ? layout.nameBox(in: fill ? CGRect(origin: .zero, size: geo.size) : layout.picture) : nil

                    if reelsTap {
                        // under quit, the guide, Run and Start, which keep their own taps
                        ReelsTapView().frame(width: geo.size.width, height: geo.size.height)
                        if reels.hint {
                            ReelsHint()
                                .frame(width: geo.size.width)
                                .offset(y: ReelsHint.top(picture: fill ? CGRect(origin: .zero, size: geo.size) : layout.picture,
                                                         bottom: geo.size.height - safe.bottom * 0.5))
                                .transition(.opacity)
                        }
                    }

                    // the tray does what the pad would in the battle menu: the pad steps aside
                    // while it's up, and quit and the guide stay. So it does while the side tray
                    // is open, which is opened for a look and comes first
                    TouchPadView(layout: layout, guideOpen: guideInPanel && layout.panel != nil, onGuide: {
                        if layout.panel != nil { guideInPanel.toggle() } else { guideFull = true }
                    }, padHidden: trayShown || quietShown || reelsTap || (sideTrayAllowed && sideTray),
                       startAbove: sideTrayAllowed && sideTray ? nil : trayShown ? trayTop : geo.size.height,
                       canRun: single && inBattle && !(sideTrayAllowed && sideTray),
                       nameBox: nameBox) { confirmQuit = true }

                    // the pad's buttons, whether or not they show right now
                    let pad = layout.padItems(shown: PadSettings.shown(padHiddenList),
                                              adjust: PadSettings.layouts(padLayoutJSON)[layout.padKey] ?? [:])
                    // Enemy HP: with the battle tray up, between turns with Minimal, or all battle long.
                    // Then the pad can come back at any time: the list keeps clear of it all battle,
                    // but with Minimal, where it only does when the tray is put away or for slot reels
                    if (trayShown || quietShown || hudAlways) && enemiesShown && companion.mode == "battle" {
                        BattleHud(state: companion, picture: fill ? CGRect(origin: .zero, size: geo.size) : layout.picture,
                                  pad: hudAlways && !(minimal && (trayShown || quietShown)) ? pad.map(\.frame) : [])
                            .transition(.opacity)
                    }
                    if let huds, !onTV {
                        // clear of the camera and the round corners
                        let x0 = fillWidth ? 0 : layout.picture.minX, x1 = fillWidth ? geo.size.width : layout.picture.maxX
                        let left = max(x0, safe.leading), top = max(layout.picture.minY, safe.top)
                        let clear = CGRect(x: left, y: top, width: min(x1, geo.size.width - safe.trailing) - left,
                                           height: min(layout.picture.maxY, geo.size.height - safe.bottom * 0.5) - top)
                        if huds.enemies {
                            BattleHud(state: huds.state, picture: clear, whole: layout.picture, pad: pad.map(\.frame))
                                .transition(.opacity)
                        }
                        if huds.party {
                            // on a small picture under it, if the pad leaves room there
                            if let row = layout.partyRow(safe: safe, pad: pad) {
                                PartyRow(state: huds.state, row: row).transition(.opacity)
                            } else {
                                PartyHud(state: huds.state, picture: clear).transition(.opacity)
                            }
                        }
                    }
                    if quietShown {
                        let drawn = fill ? CGRect(origin: .zero, size: geo.size) : layout.picture
                        // clear of the camera, the round corners and the home indicator
                        let right = min(drawn.maxX, geo.size.width - safe.trailing)
                        let bottom = min(drawn.maxY, geo.size.height - safe.bottom * 0.5)
                        if parts.shows(.party, way) {
                            PartyHud(state: companion, picture: CGRect(x: drawn.minX, y: drawn.minY, width: right - drawn.minX,
                                                                       height: bottom - drawn.minY))
                                .transition(.opacity)
                        }
                        // the tray's bar, where it went down: a tap brings the pad until the next turn
                        Capsule().fill(.white.opacity(0.3)).frame(width: 44, height: 4)
                            .frame(width: 160, height: 32)
                            .contentShape(Rectangle())
                            .onTapGesture { withAnimation(.easeOut(duration: 0.2)) { trayHidden = true } }
                            .accessibilityElement()
                            .accessibilityAddTraits(.isButton)
                            .accessibilityLabel("Show the on-screen pad until the next turn")
                            .offset(x: (geo.size.width - 160) / 2, y: geo.size.height - safe.bottom - 32)
                            .transition(.opacity)
                            .zIndex(1)
                    }
                    if trayAway {
                        let back = { withAnimation(.spring(duration: 0.3)) { trayHidden = false } }
                        Image(systemName: "chevron.compact.up").font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                            .frame(width: 60, height: 18)
                            .background(.black.opacity(0.55), in: Capsule())
                            .overlay(Capsule().strokeBorder(.white.opacity(0.25)))
                            .frame(width: 160, height: 32)
                            .contentShape(Rectangle())
                            .onTapGesture(perform: back)
                            .gesture(DragGesture(minimumDistance: 8).onEnded { if $0.translation.height < -20 { back() } })
                            .accessibilityElement()
                            .accessibilityAddTraits(.isButton)
                            .accessibilityLabel("Bring back the battle tray")
                            .accessibilityAction(.default, back)
                            .offset(x: (geo.size.width - 160) / 2, y: geo.size.height - safe.bottom * 0.5 - 32)
                            .transition(.opacity)
                            .zIndex(1)
                    }
                    if trayShown {
                        // the whole width, from the top of the game's own battle windows (y 342
                        // of 480) down, so it never covers the fighters, who the game keeps above
                        let drawn = fill ? CGRect(origin: .zero, size: geo.size) : layout.picture
                        let top = drawn.minY + drawn.height * 342 / 480
                        let height = max(0, geo.size.height - top)
                        // An iPhone Duo's outer screen: its camera is either in the top left corner,
                        // clear of the tray, which then starts at the very edge, or in the bottom
                        // right one, where the tray keeps its OK above it. That side's screen
                        // corners are round at the bottom then, so the left gets a margin.
                        let outer = geo.size.height < 520 && geo.size.width < geo.size.height * 1.6
                        BattleTray(state: companion, onHide: { withAnimation(.easeIn(duration: 0.25)) { trayHidden = true } },
                                   inset: EdgeInsets(top: 0, leading: !outer ? safe.leading : safe.trailing > 0 ? 6 : 0,
                                                     bottom: safe.bottom * 0.5, trailing: safe.trailing),
                                   cameraStrip: outer ? safe.trailing : 0)
                            .frame(width: geo.size.width, height: height)
                            .geometryGroup()    // its rows and buttons rise with it, not after it
                            .offset(x: 0, y: geo.size.height - height)
                            .transition(.move(edge: .bottom))
                            .zIndex(1)      // without one it drops behind the game as it leaves, and just vanishes
                    }

                    if sideTrayAllowed && !sideTray && !reelsTap && parts.shows(.handle, way) && sideTrayOpener == .button {
                        // the round button: where the player has it, above the battle tray and clear of
                        // quit and the like, which it could otherwise cover for good
                        let padAway = trayShown || quietShown
                        let adjust = PadSettings.layouts(padLayoutJSON)[layout.padKey] ?? [:]
                        let start = padAway ? layout.startAlone(shown: PadSettings.shown(padHiddenList), adjust: adjust,
                                                                above: trayShown ? trayTop : geo.size.height, box: nameBox) : []
                        let item = layout.trayButton(safe: safe, right: sideTrayRight, adjust: adjust[.tray], above: sideTrayHeight,
                                                     box: padAway || !layout.showsPad ? nameBox : nil,
                                                     buttons: start.map(\.frame) + (nameBox.map { [$0] } ?? []))
                        Button { openSideTray() } label: {
                            SideTrayButton(glow: missablesHere, right: sideTrayRight, side: item.size.width)
                                // no smaller to the finger than this
                                .padding(max(0, (44 - item.size.width) / 2))
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .position(item.center)
                        .animation(.easeInOut(duration: 0.2), value: item.center)
                        .transition(.opacity)
                        .zIndex(2)
                    } else if sideTrayAllowed && !sideTray && !reelsTap && parts.shows(.handle, way) {
                        // the side tray's grab handle, halfway down its edge: a tap or a pull opens
                        // it. At the very edge on an iPhone Duo, whose camera is in a corner (its
                        // screens are under 1.5:1; known by shape, as the hinge may not have
                        // reported yet); on other iPhones (1.78:1 and up) the camera can be halfway
                        // down that edge, so it keeps clear
                        let clear = geo.size.width < geo.size.height * 1.6 ? 0 : sideInset
                        // and of the buttons that stay beside the battle tray
                        let top = layout.topButtons(box: nameBox)
                        let start = layout.startAlone(shown: PadSettings.shown(padHiddenList),
                                                      adjust: PadSettings.layouts(padLayoutJSON)[layout.padKey] ?? [:],
                                                      above: trayShown ? trayTop : geo.size.height, box: nameBox)
                        let handle = PlayLayout.handleFrame(x: sideTrayRight ? geo.size.width - 28 - clear : clear, height: sideTrayHeight,
                                                            buttons: trayShown || quietShown ? [layout.topFrame(top.guide), layout.topFrame(top.run)]
                                                                + start.map(\.frame) : [])
                        SideTrayHandle(glow: missablesHere, right: sideTrayRight)
                            .frame(width: 28, height: 96)
                            .contentShape(Rectangle())
                            .onTapGesture { openSideTray() }
                            .gesture(DragGesture(minimumDistance: 8).onEnded {
                                if $0.translation.width * inward > 20 { openSideTray() }
                            })
                            .offset(x: handle.minX, y: handle.minY)
                            .transition(.opacity)
                            .zIndex(2)
                    }
                    if sideTrayAllowed && sideTray {
                        // a tap on the game beside it puts it away
                        Color.black.opacity(0.25)
                            .frame(width: geo.size.width, height: sideTrayHeight)
                            .contentShape(Rectangle())
                            .onTapGesture { closeSideTray() }
                            .transition(.opacity)
                            .zIndex(2)      // as the battle tray's: seen on the way out too
                        let width = min(400, geo.size.width * 0.45) + sideInset
                        SideTray(state: companion, onClose: closeSideTray, right: sideTrayRight, inset: sideInset)
                            .frame(width: width, height: sideTrayHeight)
                            .overlay(alignment: sideTrayRight ? .leading : .trailing) {
                                // the same handle on its inner edge: a tap or a push back closes it
                                SideTrayHandle(right: sideTrayRight)
                                    .frame(width: 28, height: 96)
                                    .contentShape(Rectangle())
                                    .onTapGesture { closeSideTray() }
                                    .offset(x: 14 * inward)
                            }
                            .geometryGroup()    // what comes in while it slides (a map) slides with it
                            .offset(x: sideTrayRight ? geo.size.width - width : 0)
                            .transition(.move(edge: sideTrayRight ? .trailing : .leading))
                            .zIndex(3)
                    }
                }
                .panelLook(panelStyle, windowColors: layout.panel != nil && companion.wc.count == 4 ? companion.wc : windowColors)
                // under the tray too, whose edge they would stick out over
                .onChange(of: trayShown || (minimal && !trayHidden) || panelHides, initial: true) { _, hide in
                    ff7_ios_hide_battle_windows(hide ? 1 : 0)
                }
                .animation(.easeInOut(duration: 0.25), value: huds?.party)
                .onChange(of: onTV ? huds : nil, initial: true) { _, now in tv.hud = now }
                .task(id: [trayAllowed, battleMinimal]) {
                    // the battle tray: up the whole battle, so it doesn't keep rising and dropping
                    // between turns (the party's outlines show whose turn it is, whose ATB fills
                    // and who has a command waiting). It makes way for the pad only while someone
                    // is in a window it doesn't draw (slot reels, ...), and drops when the battle
                    // ends. The panel's state twenty times a second in battle, four times outside
                    // it (to see one start).
                    // With Minimal between turns it is up only while someone is choosing (TrayTurns),
                    // but all battle long while auto battle is on, to see what that chooses.
                    guard trayAllowed else {
                        trayUp = false
                        trayQuiet = false
                        // put away, and then the iPhone Duo is opened or the device turned: still away
                        // when the tray can show again, unless it would have come back by then
                        while trayHidden && !Task.isCancelled {
                            let s = CompanionSnapshot.read()
                            if s.mode != "battle" {
                                trayHidden = false
                                trayAwayFor = TrayPutAway()
                            } else if trayComesBack(s, asked: true) { trayHidden = false }
                            try? await Task.sleep(nanoseconds: 250_000_000)
                        }
                        return
                    }
                    var padSince: Date?
                    var turns = TrayTurns()
                    while !Task.isCancelled {
                        let s = CompanionSnapshot.read()
                        let battle = s.mode == "battle"
                        noteReels(s)
                        let turn = turns.up(choosing: s.bm.choosing && !s.bm.needsPad, auto: false, now: Date().timeIntervalSinceReferenceDate)
                        let up = !battleMinimal || s.auto == 1 || turn
                        let quiet = battle && !up && !s.bm.needsPad
                        if quiet != trayQuiet { withAnimation(.easeInOut(duration: 0.25)) { trayQuiet = quiet } }
                        if !(battle && s.bm.needsPad) { padSince = nil }
                        if battle && s.bm.needsPad {
                            // slot reels and the like: the tray would lie over them and hide the
                            // pad that stops them, so it makes way until that window closes
                            let since = padSince ?? Date()
                            padSince = since
                            if trayUp && Date().timeIntervalSince(since) > 0.1 {
                                withAnimation(.easeIn(duration: 0.2)) { trayUp = false }
                            }
                        } else if battle {
                            // put away with its handle: for this turn, or as long as auto battle is on
                            if trayComesBack(s, asked: up), trayHidden { trayHidden = false }
                            if AtbLive.news(s, to: companion) { companion = s }
                            if up != trayUp {
                                withAnimation(up ? .spring(duration: 0.3) : .easeIn(duration: 0.25)) { trayUp = up }
                            }
                        } else if trayUp || trayHidden {
                            withAnimation(.easeIn(duration: 0.25)) { trayUp = false }
                            trayHidden = false
                            trayAwayFor = TrayPutAway()
                        }
                        try? await Task.sleep(nanoseconds: battle ? 50_000_000 : 250_000_000)
                    }
                }
                .task(id: single) {
                    // whether a battle is on, four times a second, for the Run button
                    while single && !Task.isCancelled {
                        let battle = CompanionSnapshot.read().mode == "battle"
                        if battle != inBattle { inBattle = battle }
                        try? await Task.sleep(nanoseconds: 250_000_000)
                    }
                    inBattle = false
                }
                .task(id: single && !controller && !trayAllowed) {
                    // the slot reels with the battle tray switched off (with it, its own task sees them)
                    while single && !controller && !trayAllowed && !Task.isCancelled {
                        let s = CompanionSnapshot.read()
                        noteReels(s)
                        try? await Task.sleep(nanoseconds: s.mode == "battle" ? 50_000_000 : 250_000_000)
                    }
                }
                .task(id: hudAlways) {
                    // Enemy HP with Always show: the battle's state when the battle tray isn't
                    // reading it (switched off, a controller, put away for the slot reels). Twenty
                    // times a second in battle, four outside it (to see one start).
                    while hudAlways && !Task.isCancelled {
                        let next = CompanionSnapshot.read()
                        if next.mode == "battle" || companion.mode == "battle" {
                            if AtbLive.news(next, to: companion) { companion = next }
                        }
                        try? await Task.sleep(nanoseconds: next.mode == "battle" ? 50_000_000 : 250_000_000)
                    }
                }
                // ready before the side tray first slides in with it
                .onChange(of: sideTrayAllowed, initial: true) { if sideTrayAllowed { WorldMap.shared.load() } }
                .task(id: sideTrayAllowed && missablesOn) {
                    // whether the story is in a missable stretch, once a second, for the handle
                    while sideTrayAllowed && missablesOn && !Task.isCancelled {
                        let s = CompanionSnapshot.read()
                        let here = s.mode != "battle" && Missables.at(s.gm) != nil
                        if here != missablesHere { missablesHere = here }
                        try? await Task.sleep(nanoseconds: 1_000_000_000)
                    }
                    missablesHere = false
                }
                .task(id: sideTray && sideTrayAllowed) {
                    // the side tray's state while it is out (live HP, statuses, switches)
                    while sideTray && sideTrayAllowed && !Task.isCancelled {
                        let next = CompanionSnapshot.read()
                        if AtbLive.news(next, to: companion) { companion = next }
                        try? await Task.sleep(nanoseconds: next.mode == "battle" ? 50_000_000 : 100_000_000)
                    }
                }
                .task(id: layout.panel != nil) {
                    // the panel's state, ten times a second while it is on screen (twenty in
                    // battle, where the core refreshes it that often for the touch battle menu)
                    var turns = TrayTurns()
                    while layout.panel != nil && !Task.isCancelled {
                        let next = CompanionSnapshot.read()
                        noteReels(next)     // for Single Screen Mode, should the iPhone Duo be closed meanwhile
                        if AtbLive.news(next, to: companion) { companion = next }
                        let choosing = turns.up(choosing: next.mode == "battle" && next.bm.choosing, auto: next.auto == 1,
                                                now: Date().timeIntervalSinceReferenceDate)
                        if choosing != panelChoosing { panelChoosing = choosing }
                        try? await Task.sleep(nanoseconds: next.mode == "battle" ? 50_000_000 : 100_000_000)
                    }
                }
                .task {
                    // achievements unlocked while playing: a banner for each, a few seconds long
                    // (the first reading is where this session already is, so none repeats)
                    var seen: Int?
                    var announced = 0          // Enemy Skills already noted in this battle
                    while !Task.isCancelled {
                        let s = CompanionSnapshot.read()
                        if s.wc.count == 4, s.wc != windowColors {
                            windowColors = s.wc
                            tv.windowColors = s.wc
                        }
                        // Enemy Skills to learn: a note when a battle starts (or a new enemy
                        // brings one in), once per skill per battle
                        if s.mode != "battle" {
                            announced = 0
                        } else if eskillAlerts, let text = ESkillBanner.text(s, skip: &announced) {
                            EventLog.write("E.Skill to learn: \(text)")
                            withAnimation(.spring(duration: 0.4)) { eskillNote = text }
                            Task {
                                try? await Task.sleep(nanoseconds: 5_000_000_000)
                                withAnimation(.easeIn(duration: 0.3)) { if eskillNote == text { eskillNote = nil } }
                            }
                        }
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
                .onReceive(NotificationCenter.default.publisher(for: Hotkey.sideTrayPressed)) { _ in
                    guard sideTrayAllowed else { return }
                    if sideTray { closeSideTray() } else { openSideTray() }
                }
                .onAppear {
                    lockOrientation(for: geo.size)
                    PadSettings.rememberInsets(safe, for: geo.size)
                }
                .onChange(of: geo.size) { PadSettings.rememberInsets(safe, for: geo.size) }
                .onChange(of: safe) { PadSettings.rememberInsets(safe, for: geo.size) }
                .onChange(of: allowsPortrait(geo.size)) { lockOrientation(for: geo.size) }
                .watchHinge { hingeOpen = $0 }
            }
            .ignoresSafeArea()
        }
        .background(Color.black)
        .background(TVAccessory().frame(width: 0, height: 0).allowsHitTesting(false))   // offers the TV its scene
        .overlay {
            if let cover = resumeCover {
                ResumeCover(info: cover.info, art: cover.art) {
                    withAnimation(.easeOut(duration: 0.35)) { resumeCover = nil; tv.resumeCover = nil }
                }
                .transition(.opacity)
                .onAppear { ResumeState.launching = nil }
            }
        }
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
        .overlay {
            if touchResumes {
                Color.clear.contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0).onChanged { _ in foundInFront("a touch") })
                    .accessibilityHidden(true)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .fullScreenCover(isPresented: $guideFull) {
            GuideView { guideFull = false }
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
        .onChange(of: guideFull) { updatePause() }
        .sheet(isPresented: $reporting) { ReportView() }
        .onChange(of: reporting) { updatePause() }
        .confirmationDialog("Quit the game?", isPresented: $confirmQuit, titleVisibility: .visible) {
            Button("Quit", role: .destructive) { quit() }
            Button("Report a Problem") { reporting = true }
        } message: {
            Text("FF7Recomp closes. Open it again to play. Progress since your last save is lost.")
        }
        .onAppear {
            tv.resumeCover = resumeCover   // before the game, so the TV never shows the logos
            tv.gameOpen = true
            EventLog.write("play view open\(tv.connected ? " (TV mode)" : "") \(EventLog.audioState())")
            PadInput.shared.startControllers()
        }
        .onChange(of: resumeCover != nil, initial: true) { _, up in PadInput.shared.hotkeysOff = up }
        .task { await bootWhenLandscape() }
        // Paused by another app's audio (a picture-in-picture video, music) while FF7Recomp is in
        // front: iOS sends nothing when that audio stops, so look once a second and take the
        // sound back once nothing else plays (a call still holds it: reclaiming fails then)
        .task(id: audioInterrupted) {
            while audioInterrupted, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard front.inFront else { continue }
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
        // FF7_TEST_SAVESTATE=s20,l30,l40,a50: save (s) or load (l) a state, or switch auto battle (a), that many seconds after
        // the play view opens (simulator tests of save states without the status panel's buttons)
        .task {
            let steps = (ProcessInfo.processInfo.environment["FF7_TEST_SAVESTATE"] ?? "").split(separator: ",")
            var last = 0.0
            for step in steps {
                guard let kind = step.first, let at = Double(step.dropFirst()) else { continue }
                try? await Task.sleep(for: .seconds(max(0, at - last)))
                last = at
                ff7_ios_companion_command(kind == "l" ? 3 : kind == "a" ? 7 : 2)
            }
        }
        // FF7_TEST_BANNER=25: the unlock banner 25 s in, held up (screenshots of the banner)
        .task {
            guard let at = Double(ProcessInfo.processInfo.environment["FF7_TEST_BANNER"] ?? "") else { return }
            try? await Task.sleep(for: .seconds(at))
            withAnimation(.spring(duration: 0.4)) { unlocked = ("First Blood", 5) }
        }
        #endif
        .onReceive(NotificationCenter.default.publisher(for: .GCControllerDidConnect)) { _ in
            controller = Self.hasGamepad()
        }
        .onReceive(NotificationCenter.default.publisher(for: .GCControllerDidDisconnect)) { _ in
            controller = Self.hasGamepad()
        }
        // Leaving the app, the app switcher, Control Center, a call: the game stops at its next
        // frame with its sound, and goes on where it was when FF7Recomp is back in front.
        .onChange(of: scenePhase) { oldPhase, _ in
            if scenePhase == .active, !FrontWatch.stuckTest.isEmpty { return }
            EventLog.write("scene \(scenePhase)")
            front.moved(to: scenePhase)
            touchResumes = false
            if scenePhase == .active { reclaimAudio() }
            // leaving the screen: the resume state first, while the game may still draw
            if oldPhase == .active && scenePhase == .inactive { saveResumeState() }
            if scenePhase == .background { finishResumeState() }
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
        // The phase can miss the way back (FrontWatch): while it isn't active, look once a second.
        .task(id: front.phase) {
            while front.phase != .active, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, !front.inFront else { continue }
                if FrontWatch.windowActive, FrontWatch.stuckTest != "touch" { foundInFront("UIKit") } else { touchResumes = true }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIScene.willDeactivateNotification)) { note in
            guard FrontWatch.isDevice(note), front.leave() else { return }
            EventLog.write("leaving (UIKit), scene \(front.phase)")
            saveResumeState()
            updatePause()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIScene.didEnterBackgroundNotification)) { note in
            guard FrontWatch.isDevice(note), front.leave() else { return }
            EventLog.write("in the background (UIKit), scene \(front.phase)")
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
        .onChange(of: unlocked?.name) { tv.unlocked = parts.shows(.awards, .tv) ? unlocked : nil }
        .onChange(of: eskillNote) { tv.eskillNote = parts.shows(.skills, .tv) ? eskillNote : nil }
        .onChange(of: tv.connected) { _, on in EventLog.write(on ? "TV mode: the game on the TV" : "TV mode off: the game back here") }
        .onDisappear {
            tv.gameOpen = false
            tv.resumeCover = nil
            tv.unlocked = nil
            tv.eskillNote = nil
            tv.hud = nil
            tv.windowColors = []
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

    /// The scene phase says the app isn't in front, and `by` says it is: the game goes on.
    private func foundInFront(_ by: String) {
        touchResumes = false
        guard front.find() else { return }
        EventLog.write("in front (\(by)), though the scene is \(front.phase)")
        reclaimAudio()
        updatePause()
    }

    private func updatePause() {
        // the full-screen guide pauses the game; the guide in the panel does not (the game is in view)
        let away = front.away(hold: resumeHold)
        let pause = away || audioInterrupted || guideFull || reporting
        let was = ff7_platform_paused() != 0
        ff7_platform_set_paused(pause ? 1 : 0)
        if pause != was {
            EventLog.write("\(pause ? "paused" : "resumed") (scene \(front.phase)\(front.found ? " but in front" : ""), call \(audioInterrupted), guide \(guideFull)) \(EventLog.audioState())")
        }
    }

    /// A controller the game can be played with (a full gamepad: d-pad, four face buttons,
    /// shoulders). Then the on-screen pad is not drawn, as on the AYN Thor.
    static func hasGamepad() -> Bool {
        // FF7_TOUCHPAD=1: as if no controller were connected (testing, a controller nearby)
        if ProcessInfo.processInfo.environment["FF7_TOUCHPAD"] == "1" { return false }
        return GCController.controllers().contains { $0.extendedGamepad != nil }
    }

    /// The tray put away with its handle comes back; `asked`: it would be up for whoever is choosing.
    private func trayComesBack(_ s: CompanionSnapshot, asked: Bool) -> Bool {
        let who = s.bm.who
        let id = s.bm.choosing && asked ? s.party.indices.contains(who) ? s.party[who].id : 100 + who : nil
        return trayAwayFor.comesBack(who: id, auto: s.auto == 1)
    }

    private func noteReels(_ s: CompanionSnapshot) {
        // a tap the engine is still carrying out (the game takes none while an attack plays) counts as
        // a press for as long, there and here
        if s.bm.busy == 1 { PadInput.shared.notePress() }
        var now = reels
        now.note(s.mode == "battle" && s.bm.reels, auto: s.auto == 1,
                 lastPress: PadInput.shared.lastPress, now: ProcessInfo.processInfo.systemUptime)
        if now != reels { withAnimation(.easeInOut(duration: 0.15)) { reels = now } }
    }

    private func openSideTray() {
        // what it shows is read before it slides in: nothing reads it while no tray or panel is up
        let now = CompanionSnapshot.read()
        if AtbLive.news(now, to: companion) { companion = now }
        withAnimation(.spring(duration: 0.3)) { sideTray = true }
    }
    private func closeSideTray() { withAnimation(.spring(duration: 0.3)) { sideTray = false } }

    private func allowsPortrait(_ size: CGSize) -> Bool { PlayOrientation.allowsPortrait(size, hingeOpen: hingeOpen) }

    private func lockOrientation(for size: CGSize) {
        PlayOrientation.lock(for: size, hingeOpen: hingeOpen)
    }

    /// Ends the game: the lifted game boots once per process (its guest memory is fixed), so
    /// it cannot stop and start again inside the app, and leaving its thread running kept its
    /// sound playing. Closing the app stops it all; the next launch starts fresh.
    /// The game boots once per process, so Quit ends the process. Not with exit(): its cleanup
    /// destroys the renderer's globals while the game thread is still drawing (that aborted on
    /// quit, after a crash report in the engine log). The game is paused first (it stops at a
    /// frame boundary, sound off), the logs are flushed, and the process ends without cleanup.
    /// Quit: the game pauses, its saves go to Steam Cloud (when on; at most 15 s), then it ends.
    /// Pick up where you left off (ResumeState): a save state as the app leaves the screen. Not
    /// while the game is already stopped (a call, the guide, a report: it could not reach its
    /// next frame), nor twice within 15 s (Control Center pulled down and up again).
    private func saveResumeState() {
        let now = CompanionSnapshot.read()
        guard ResumeState.enabled, booted, !quitting, !resumeHold, resumeCover == nil, ff7_platform_paused() == 0,
              ["field", "world", "battle", "menu"].contains(now.mode),   // a game going, not the title
              Date().timeIntervalSince(lastResumeSave) > 15 else { return }
        lastResumeSave = Date()
        ff7_ios_resume_save()
        ResumeParty.keep(now)   // who is there, for the home screen
        guard ff7_ios_savestate_status() == 2 else { return }
        resumeHold = true
        Task {
            var waited = 0
            while waited < 50 && ff7_ios_savestate_status() == 2 && front.phase == .inactive {
                try? await Task.sleep(for: .milliseconds(10))
                waited += 1
            }
            resumeHold = false
            EventLog.write("resume state \(ff7_ios_savestate_status() == 2 ? "not taken yet" : "taken")")
            updatePause()
        }
    }

    /// In the background the game is stopped; the state taken is still being written: iOS
    /// gives the app a little time for it.
    private func finishResumeState() {
        guard ff7_ios_savestate_status() == 1 else { return }
        let id = UIApplication.shared.beginBackgroundTask(withName: "Resume state")
        Task.detached {
            var waited = 0
            while waited < 200 && ff7_ios_savestate_status() == 1 {
                try? await Task.sleep(for: .milliseconds(50))
                waited += 1
            }
            await UIApplication.shared.endBackgroundTask(id)
        }
    }

    private func quit() {
        ResumeState.discard(.standard)   // the player chose to stop: no "Continue where you left off?"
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

/// "Achievement unlocked", shown over the top of the picture for a few seconds.
struct AchievementBanner: View {
    let name: String
    let points: Int
    /// Read from across a room: TV type sizes.
    var onTV = false

    var body: some View {
        HStack(spacing: onTV ? 20 : 10) {
            Image(systemName: "trophy.fill")
                .font(onTV ? .system(size: 40) : .title3)
                .foregroundStyle(Color(red: 1, green: 0.82, blue: 0.3))
            VStack(alignment: .leading, spacing: 1) {
                Text("Achievement unlocked")
                    .font(onTV ? .system(size: 22, weight: .semibold) : .caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.7))
                Text(name)
                    .font(onTV ? .system(size: 30, weight: .semibold) : .callout.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
            }
            if points > 0 {
                Text("\(points)")
                    .font(onTV ? .system(size: 22, weight: .bold).monospacedDigit() : .caption.weight(.bold).monospacedDigit())
                    .foregroundStyle(.black)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Color(red: 1, green: 0.82, blue: 0.3), in: Capsule())
            }
        }
        .padding(.horizontal, onTV ? 28 : 14).padding(.vertical, onTV ? 18 : 9)
        .bannerGround()
        .accessibilityElement(children: .combine)
    }
}
