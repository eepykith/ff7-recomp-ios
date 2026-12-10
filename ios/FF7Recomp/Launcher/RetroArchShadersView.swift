import SwiftUI

/// Settings › Display › RetroArch shader: libretro's slang shader pack (downloaded here), a
/// preset for the game's picture, and a slider for each of the preset's parameters
/// (RetroArchShaders). As FF7Recomp for Android's Settings › RetroArch shaders (2.0.18).
struct RetroArchShadersView: View {
    @ObservedObject var shaders = RetroArchShaders.shared
    @State private var params: [RetroArchShaders.Param] = []
    @State private var changed: [String: Float] = [:]

    var body: some View {
        Form {
            packSection
            Section {
                NavigationLink {
                    PresetPicker(shaders: shaders)
                } label: {
                    LabeledContent("Preset", value: shaders.preset.isEmpty ? "Off" : RetroArchShaders.label(shaders.preset))
                }
                .disabled(shaders.presets.isEmpty)
                if !shaders.preset.isEmpty {
                    Button("Turn off", role: .destructive) { shaders.preset = "" }
                }
            } header: {
                Text("Shader")
            } footer: {
                VStack(alignment: .leading, spacing: 6) {
                    Text("RetroArch's shader presets (CRT-Royale, scanlines, LCD grids, smoothing and many more) draw the game's picture through libretro's shaders. Some heavy presets cost frame rate and battery. Applies the next time the game starts.")
                    if let s = shaders.lastStatus() {
                        Text(s.what == "on" ? "Last start: the preset ran." : "Last start: off, \(s.what)\(s.detail.isEmpty ? "" : ": \(s.detail)")")
                            .foregroundStyle(s.what == "on" ? Color.secondary : Color.orange)
                    }
                }
            }
            if !params.isEmpty {
                Section {
                    ForEach(params) { p in
                        ParamRow(param: p, value: Binding(
                            get: { changed[p.name] ?? p.initial },
                            set: { v in
                                if abs(v - p.initial) < 0.0001 { changed[p.name] = nil } else { changed[p.name] = v }
                                shaders.setChanged(changed, for: shaders.preset)
                            }))
                    }
                    if !changed.isEmpty {
                        Button("Reset all") {
                            changed = [:]
                            shaders.setChanged([:], for: shaders.preset)
                        }
                    }
                } header: {
                    Text("Parameters")
                }
            }
        }
        .navigationTitle("RetroArch shader")
        .task(id: shaders.preset) { await loadParams() }
    }

    @ViewBuilder private var packSection: some View {
        Section {
            switch shaders.download {
            case .downloading(let done, let total):
                ProgressRow(title: "Downloading", done: Double(done), total: Double(total), bytes: true)
                Button("Cancel", role: .cancel) { shaders.cancelDownload() }
            case .unpacking(let done, let total):
                ProgressRow(title: "Unpacking", done: Double(done), total: Double(total), bytes: true)
                Button("Cancel", role: .cancel) { shaders.cancelDownload() }
            case .idle, .failed:
                Button(shaders.havePack ? "Download again" : "Download RetroArch shaders") { shaders.startDownload() }
                if case .failed(let why) = shaders.download {
                    Text(why).foregroundStyle(.orange)
                }
            }
        } header: {
            Text("Shader pack")
        } footer: {
            Text(shaders.havePack
                 ? "\(shaders.presets.count) presets from libretro's slang shader pack."
                 : "libretro's slang shader pack, the one RetroArch downloads (about 50 MB). It comes from buildbot.libretro.com.")
        }
    }

    private func loadParams() async {
        let preset = shaders.preset
        guard !preset.isEmpty else { params = []; changed = [:]; return }
        let url = shaders.url(of: preset)
        let found = await Task.detached { RetroArchShaders.params(of: url) }.value
        guard preset == shaders.preset else { return }
        params = found
        let names = Set(found.map(\.name))
        changed = shaders.changed(preset).filter { names.contains($0.key) }
    }
}

/// A searchable list of every preset.
private struct PresetPicker: View {
    @ObservedObject var shaders: RetroArchShaders
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""

    private var shown: [String] {
        let words = search.lowercased().split(separator: " ")
        guard !words.isEmpty else { return shaders.presets }
        return shaders.presets.filter { p in
            let l = p.lowercased()
            return words.allSatisfy { l.contains($0) }
        }
    }

    var body: some View {
        List {
            ForEach(shown, id: \.self) { p in
                Button {
                    shaders.preset = p
                    dismiss()
                } label: {
                    HStack {
                        Text(RetroArchShaders.label(p)).foregroundStyle(.primary)
                        Spacer()
                        if p == shaders.preset { Image(systemName: "checkmark").foregroundStyle(Color.accentColor) }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .searchable(text: $search, prompt: "Search presets, e.g. crt royale")
        .navigationTitle("Preset")
    }
}

/// One of the preset's parameters: its name, a slider over its range, and the value.
private struct ParamRow: View {
    let param: RetroArchShaders.Param
    @Binding var value: Float

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(param.desc.isEmpty ? param.name : param.desc).lineLimit(2)
                Spacer()
                Text(formatted).monospacedDigit().foregroundStyle(.secondary)
            }
            if param.max > param.min {
                Slider(value: Binding(get: { Double(value) }, set: { value = snap(Float($0)) }),
                       in: Double(param.min)...Double(param.max))
            }
        }
    }

    private func snap(_ v: Float) -> Float {
        guard param.step > 0 else { return v }
        let n = ((v - param.min) / param.step).rounded()
        return min(max(param.min + n * param.step, param.min), param.max)
    }

    private var formatted: String {
        let decimals = param.step > 0 && param.step < 1 ? min(3, Int(ceil(-log10(Double(param.step))))) : (param.step == 0 ? 2 : 0)
        return String(format: "%.\(decimals)f", value)
    }
}

private struct ProgressRow: View {
    let title: String
    let done, total: Double
    let bytes: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                if total > 0 {
                    Text("\(mb(done)) of \(mb(total))").monospacedDigit().foregroundStyle(.secondary)
                } else if done > 0 {
                    Text(mb(done)).monospacedDigit().foregroundStyle(.secondary)
                }
            }
            if total > 0 { ProgressView(value: min(done, total), total: total) } else { ProgressView() }
        }
    }

    private func mb(_ b: Double) -> String { String(format: "%.0f MB", b / 1_048_576) }
}
