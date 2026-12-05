using System.Diagnostics;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.Win32;

namespace FF7RecompBuilder;

/// Your FINAL FANTASY VII: finds it in Steam's libraries and checks it is the game FF7Recomp is
/// made from (the same checks as the Mac Builder's Builder.check).
static class Game
{
    public const string FolderName = "FINAL FANTASY VII Steam Edition";
    const string ExeSha1 = "ac306ae92615af75ff36bba6347c67ca1284151d";   // ff7\resources\ff7_1.02\ff7_en

    public sealed record Result(string? Root, string? Problem);

    static string Exe(string root) => Path.Combine(root, "ff7", "resources", "ff7_1.02", "ff7_en");

    static bool Has(string root) =>
        File.Exists(Exe(root)) && Directory.Exists(Path.Combine(root, "ff7", "workingdir", "data", "field"));

    public static Result Check(string picked)
    {
        var root = picked.TrimEnd('\\', '/');
        if (!Has(root))
        {
            var parent = Path.GetDirectoryName(root);
            if (string.Equals(Path.GetFileName(root), "ff7", StringComparison.OrdinalIgnoreCase) && parent != null && Has(parent))
                root = parent;
            else
                return new(null, $"This folder does not hold the game. Pick \"{FolderName}\", the folder with ff7 inside (not ff7\\workingdir).");
        }
        string sha;
        try
        {
            using var f = File.OpenRead(Exe(root));
            sha = Convert.ToHexString(SHA1.HashData(f)).ToLowerInvariant();
        }
        catch (Exception e)
        {
            return new(null, $"Cannot read {Exe(root)}: {e.Message}");
        }
        if (sha != ExeSha1)
            return new(null, $"This ff7_en (SHA-1 {sha[..12]}…) is patched or from another release, such as the 2013 Steam version. FF7Recomp is made from the one in the 2026 Steam re-release (ff7\\resources\\ff7_1.02): no patch or older version is needed. If you use 7th Heaven or other mods, verify the game's files in Steam (Properties › Installed Files) and choose the folder again.");
        return new(root, null);
    }

    /// Steam's own folder, then every library in its libraryfolders.vdf.
    public static string? FindInSteam()
    {
        var steams = new List<string>();
        void Add(RegistryKey hive, string key, string value)
        {
            try
            {
                using var k = hive.OpenSubKey(key);
                if (k?.GetValue(value) is string s && s.Length > 0) steams.Add(s.Replace('/', '\\'));
            }
            catch { }
        }
        Add(Registry.CurrentUser, @"Software\Valve\Steam", "SteamPath");
        Add(Registry.LocalMachine, @"SOFTWARE\WOW6432Node\Valve\Steam", "InstallPath");
        Add(Registry.LocalMachine, @"SOFTWARE\Valve\Steam", "InstallPath");
        steams.Add(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), "Steam"));

        var libraries = new List<string>();
        foreach (var s in steams)
        {
            libraries.Add(s);
            var vdf = Path.Combine(s, "steamapps", "libraryfolders.vdf");
            try
            {
                if (File.Exists(vdf))
                    foreach (Match m in Regex.Matches(File.ReadAllText(vdf), "\"path\"\\s+\"([^\"]+)\""))
                        libraries.Add(m.Groups[1].Value.Replace(@"\\", @"\"));
            }
            catch { }
        }
        foreach (var lib in libraries.Distinct(StringComparer.OrdinalIgnoreCase))
        {
            var dir = Path.Combine(lib, "steamapps", "common", FolderName);
            if (Has(dir)) return dir;
        }
        return null;
    }
}

/// The parts that come with the Builder, in the builder folder next to the exe.
static class Parts
{
    public static readonly string Dir = Path.Combine(AppContext.BaseDirectory, "builder");
    public static string Python => Path.Combine(Dir, "python", "python.exe");
    public static string Script => Path.Combine(Dir, "build_ipa.py");
    public static string Kit => Path.Combine(Dir, "kit");
    public static string Toolchain => Path.Combine(Dir, "toolchain");

    public static bool Complete =>
        File.Exists(Python) && File.Exists(Script) && File.Exists(Path.Combine(Kit, "VERSION"))
        && File.Exists(Path.Combine(Toolchain, "bin", "clang.exe")) && File.Exists(Path.Combine(Toolchain, "bin", "ld64.lld.exe"));

    public static string KitVersion
    {
        get
        {
            try { return File.ReadAllText(Path.Combine(Kit, "VERSION")).Trim(); } catch { return ""; }
        }
    }

    /// Kept between builds so the next one is quicker (lifted and compiled code).
    public static readonly string Data =
        Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "FF7Recomp Builder");
    public static string Work => Path.Combine(Data, "work");
    static string GameSetting => Path.Combine(Data, "game.txt");

    public static string? SavedGame
    {
        get
        {
            try { return File.Exists(GameSetting) ? File.ReadAllText(GameSetting).Trim() : null; } catch { return null; }
        }
        set
        {
            try
            {
                Directory.CreateDirectory(Data);
                File.WriteAllText(GameSetting, value ?? "");
            }
            catch { }
        }
    }
}

/// Runs build_ipa.py with the Builder's own Python and follows its STEP / PROGRESS / ERROR / DONE
/// lines (as the Mac Builder does).
sealed class BuildRun
{
    readonly Process process;
    readonly Action<string> onLine;
    readonly Action<int> onExit;

    public BuildRun(string game, string output, Action<string> onLine, Action<int> onExit)
    {
        this.onLine = onLine;
        this.onExit = onExit;
        var psi = new ProcessStartInfo(Parts.Python)
        {
            UseShellExecute = false,
            CreateNoWindow = true,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            StandardOutputEncoding = Encoding.UTF8,
            StandardErrorEncoding = Encoding.UTF8,
            WorkingDirectory = Parts.Dir,
        };
        foreach (var a in new[] { "-u", "-I", "-B", "-X", "utf8", Parts.Script, "--kit", Parts.Kit, "--game", game,
                                  "--out", output, "--work", Parts.Work, "--toolchain", Parts.Toolchain })
            psi.ArgumentList.Add(a);
        process = new Process { StartInfo = psi, EnableRaisingEvents = true };
        process.OutputDataReceived += (_, e) => { if (e.Data != null) onLine(e.Data); };
        process.ErrorDataReceived += (_, e) => { if (e.Data != null) onLine(e.Data); };
    }

    public void Start()
    {
        Directory.CreateDirectory(Parts.Work);
        process.Start();
        process.BeginOutputReadLine();
        process.BeginErrorReadLine();
        Task.Run(() =>
        {
            process.WaitForExit();   // also waits for the last output lines
            onExit(process.ExitCode);
        });
    }

    /// Stops python and the clang it started.
    public void Stop()
    {
        try { process.Kill(entireProcessTree: true); } catch { }
    }
}
