using System.Diagnostics;

namespace FF7RecompBuilder;

static class Program
{
    [STAThread]
    static void Main()
    {
        Application.SetHighDpiMode(HighDpiMode.PerMonitorV2);
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.Run(new MainForm());
    }
}

/// One window, as on the Mac: your game, Build. The IPA it writes holds the game built from your
/// copy and your game's files: for your own devices only.
sealed class MainForm : Form
{
    enum Phase { Idle, Building, Done, Failed }

    static readonly Color Green = Color.FromArgb(0x10, 0x7C, 0x10);
    static readonly Color Orange = Color.FromArgb(0xB3, 0x50, 0x00);
    static readonly Color Red = Color.FromArgb(0xC4, 0x2B, 0x1C);
    static readonly Color Gray = SystemColors.GrayText;

    // game
    string? gameFolder;
    string? gameRoot;
    readonly Label gameStatus = Wrap("");
    readonly Label gamePath = Wrap("", mono: true);
    readonly Button choose = new() { Text = "Choose…", AutoSize = true };
    readonly Label partsMissing = Wrap("Parts of the Builder are missing (engine kit, compiler or Python): download FF7Recomp Builder for Windows again and unzip all of it.");

    // build
    Phase phase = Phase.Idle;

    // a newer Builder on GitHub (SelfUpdate): shown under the title
    readonly TableLayoutPanel updatePanel = Table(2);
    readonly Label updateText = Wrap("");
    readonly Button updateButton = new() { Text = "Update and restart", AutoSize = true, Padding = new Padding(10, 4, 10, 4) };
    SelfUpdate.Release? release;
    CancellationTokenSource? updating;
    string? output;
    BuildRun? run;
    readonly Label headline = new() { AutoSize = true, Font = new Font("Segoe UI", 11f, FontStyle.Bold), Margin = new Padding(3, 3, 3, 6) };
    readonly Label stepLabel = new() { AutoSize = true, Anchor = AnchorStyles.Left };
    readonly Label percentLabel = new() { AutoSize = true, Anchor = AnchorStyles.Right };
    readonly ProgressBar progress = new() { Minimum = 0, Maximum = 1000, Dock = DockStyle.Fill, Height = 18 };
    readonly TableLayoutPanel progressRow = Table(2);
    readonly Label outPath = Wrap("", mono: true);
    readonly Label info = Wrap("");
    readonly Button build = new() { Text = "Build FF7Recomp.ipa…", AutoSize = true, Padding = new Padding(10, 4, 10, 4) };
    readonly Button stop = new() { Text = "Stop", AutoSize = true, Padding = new Padding(10, 4, 10, 4) };
    readonly Button showFile = new() { Text = "Show in Explorer", AutoSize = true, Padding = new Padding(10, 4, 10, 4) };
    readonly CheckBox showLog = new() { Text = "Show log", AutoSize = true, Anchor = AnchorStyles.Right };
    readonly TextBox log = new()
    {
        Multiline = true, ReadOnly = true, ScrollBars = ScrollBars.Vertical, WordWrap = false, Dock = DockStyle.Fill,
        Font = new Font("Consolas", 8.5f), MinimumSize = new Size(0, 120), Visible = false,
    };

    /// Labels that wrap: a TableLayoutPanel measures an AutoSize label as one line unless its
    /// width is limited, so each one gets its cell's width as MaximumSize after every layout.
    static readonly List<Label> wrapping = new();

    public MainForm()
    {
        Text = "FF7Recomp Builder " + SelfUpdate.Current;
        Font = new Font("Segoe UI", 9f);
        AutoScaleMode = AutoScaleMode.Dpi;
        AutoScaleDimensions = new SizeF(96f, 96f);
        ClientSize = new Size(700, 660);
        MinimumSize = new Size(640, 580);
        StartPosition = FormStartPosition.CenterScreen;
        try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch { }

        var root = Table(1);
        root.Dock = DockStyle.Fill;
        root.AutoSize = false;
        root.Padding = new Padding(20);
        // rows: title, lead, game, build, log, achievements, footer. The log (when shown) takes the room left;
        // otherwise that room stays empty and the footer sits at the bottom.
        root.RowCount = 7;
        for (int i = 0; i < 7; i++) root.RowStyles.Add(new RowStyle(i == 4 ? SizeType.Percent : SizeType.AutoSize, 100));
        Controls.Add(root);

        // title
        var top = Table(1);
        var title = new FlowLayoutPanel { AutoSize = true, WrapContents = false, Margin = Padding.Empty };
        title.Controls.Add(new Label { Text = "FF7Recomp Builder", AutoSize = true, Font = new Font("Segoe UI", 20f, FontStyle.Bold) });
        title.Controls.Add(new Label { Text = "v" + SelfUpdate.Current, AutoSize = true, Font = new Font("Segoe UI", 14f), ForeColor = Gray, Margin = new Padding(6, 12, 0, 0) });
        top.Controls.Add(title, 0, 0);
        updatePanel.ColumnStyles[0] = new ColumnStyle(SizeType.Percent, 100);
        updatePanel.ColumnStyles[1] = new ColumnStyle(SizeType.AutoSize);
        updatePanel.Margin = new Padding(0, 4, 0, 8);
        updatePanel.Visible = false;
        updateText.ForeColor = Green;
        updatePanel.Controls.Add(updateText, 0, 0);
        updatePanel.Controls.Add(updateButton, 1, 0);
        top.Controls.Add(updatePanel, 0, 1);
        root.Controls.Add(top, 0, 0);
        var lead = Wrap("Builds FF7Recomp for your iPhone or iPad from your own copy of the 2026 Steam re-release of FINAL FANTASY VII (not the 2013 Steam version): the game translated for iOS/iPadOS, with your game files in it, ready to sign and install.");
        lead.ForeColor = Gray;
        lead.Margin = new Padding(3, 0, 3, 12);
        root.Controls.Add(lead, 0, 1);

        // your game
        var g = Table(3);
        g.ColumnStyles[0] = new ColumnStyle(SizeType.Absolute, 100);
        g.ColumnStyles[1] = new ColumnStyle(SizeType.Percent, 100);
        g.ColumnStyles[2] = new ColumnStyle(SizeType.AutoSize);
        g.Controls.Add(Heading("Your game"), 0, 0);
        g.Controls.Add(gameStatus, 1, 0);
        g.Controls.Add(choose, 2, 0);
        gamePath.ForeColor = Gray;
        g.Controls.Add(gamePath, 0, 1);
        g.SetColumnSpan(gamePath, 3);
        partsMissing.ForeColor = Red;
        g.Controls.Add(partsMissing, 0, 2);
        g.SetColumnSpan(partsMissing, 3);
        partsMissing.Visible = !Parts.Complete;
        root.Controls.Add(Group(g), 0, 2);

        // build
        var b = Table(1);
        b.Controls.Add(headline);
        progressRow.ColumnStyles[0] = new ColumnStyle(SizeType.Percent, 100);
        progressRow.ColumnStyles[1] = new ColumnStyle(SizeType.AutoSize);
        progressRow.Controls.Add(stepLabel, 0, 0);
        progressRow.Controls.Add(percentLabel, 1, 0);
        progressRow.Controls.Add(progress, 0, 1);
        progressRow.SetColumnSpan(progress, 2);
        b.Controls.Add(progressRow);
        outPath.ForeColor = Gray;
        b.Controls.Add(outPath);
        b.Controls.Add(info);
        var buttons = Table(2);
        buttons.ColumnStyles[0] = new ColumnStyle(SizeType.Percent, 100);
        buttons.ColumnStyles[1] = new ColumnStyle(SizeType.AutoSize);
        var left = new FlowLayoutPanel { AutoSize = true, AutoSizeMode = AutoSizeMode.GrowAndShrink, WrapContents = false, Margin = new Padding(0, 6, 0, 0) };
        left.Controls.AddRange(new Control[] { build, stop, showFile });
        buttons.Controls.Add(left, 0, 0);
        buttons.Controls.Add(showLog, 1, 0);
        b.Controls.Add(buttons);
        root.Controls.Add(Group(b), 0, 3);

        root.Controls.Add(log, 0, 4);

        // achievements: the Steam sign-in FF7Recomp on the iPhone takes over (SteamCodeForm)
        var a = Table(3);
        a.ColumnStyles[0] = new ColumnStyle(SizeType.Absolute, 100);
        a.ColumnStyles[1] = new ColumnStyle(SizeType.Percent, 100);
        a.ColumnStyles[2] = new ColumnStyle(SizeType.AutoSize);
        a.Controls.Add(Heading("Steam"), 0, 0);
        var aText = Wrap("Sync your saves with Steam Cloud and unlock your FF7 achievements on Steam from your iPhone: FF7Recomp scans a code from here to sign in.");
        aText.ForeColor = Gray;
        a.Controls.Add(aText, 1, 0);
        var code = new Button { Text = "Steam Cloud Sync and Achievements Login…", AutoSize = true };
        code.Click += (_, _) =>
        {
            using var f = new SteamCodeForm();
            f.ShowDialog(this);
        };
        a.Controls.Add(code, 2, 0);
        var achievements = Group(a);
        achievements.Margin = new Padding(0, 12, 0, 8);
        achievements.Dock = DockStyle.Top;
        root.Controls.Add(achievements, 0, 5);

        // footer
        var footer = Wrap("The IPA holds the game built from your copy and your game's files: for your own devices only, never share it. You need your own copy of the 2026 Steam re-release of FINAL FANTASY VII; the 2013 Steam version doesn't work. Not affiliated with Square Enix.");
        footer.ForeColor = Gray;
        footer.Font = new Font("Segoe UI", 8.25f);
        footer.Anchor = AnchorStyles.Left | AnchorStyles.Right | AnchorStyles.Bottom;
        root.Controls.Add(footer, 0, 6);

        choose.Click += (_, _) => ChooseFolder();
        build.Click += (_, _) => SaveAs();
        stop.Click += (_, _) => Stop();
        showFile.Click += (_, _) => { if (output != null) Process.Start("explorer.exe", $"/select,\"{output}\""); };
        showLog.CheckedChanged += (_, _) => log.Visible = showLog.Checked;
        FormClosing += OnClosing;
        root.Layout += (_, _) => { if (IsHandleCreated) BeginInvoke(FitWrapping); };
        Shown += (_, _) => FitWrapping();
        Shown += async (_, _) => ShowUpdate(await SelfUpdate.CheckAsync());
        updateButton.Click += (_, _) => RunUpdate();

        // a folder chosen before, else Steam's libraries
        var saved = Parts.SavedGame;
        if (!string.IsNullOrEmpty(saved) && Directory.Exists(saved)) SetGame(saved);
        else
        {
            var found = Game.FindInSteam();
            if (found != null) SetGame(found);
        }
        ShowPhase(Phase.Idle);
        RefreshGame(null);
    }

    void ShowUpdate(SelfUpdate.Release? r)
    {
        release = r;
        if (r == null || IsDisposed) return;
        var mb = r.Size > 0 ? $" ({r.Size / 1_000_000} MB)" : "";
        updateText.Text = $"Builder Update Available - v{r.Version}. You have {SelfUpdate.Current}. The update downloads{mb}, replaces this Builder and opens it again. Your game and builds stay.";
        updateButton.Text = "Update and restart";
        updateButton.Enabled = phase != Phase.Building;
        updatePanel.Visible = true;
        FitWrapping();
    }

    async void RunUpdate()
    {
        if (release == null) return;
        if (updating != null) { updating.Cancel(); return; }
        if (!SelfUpdate.CanWrite())
        {
            updateText.Text = $"The Builder can't write to its folder ({AppContext.BaseDirectory.TrimEnd('\\')}). Move the FF7Recomp Builder folder somewhere of yours (Documents) and update again, or download the new Builder by hand.";
            updateText.ForeColor = Orange;
            updateButton.Text = "Open release page";
            SelfUpdate.OpenPage(release.Page);
            return;
        }
        updating = new CancellationTokenSource();
        updateButton.Text = "Cancel";
        build.Enabled = false;
        var progress = new Progress<double>(f => updateText.Text = $"Downloading the new Builder… {(int)Math.Round(f * 100)} %");
        try
        {
            await SelfUpdate.PrepareAsync(release, progress, updating.Token);
            updateText.Text = "Putting the new Builder in place…";
            Close();
        }
        catch (OperationCanceledException)
        {
            updating = null;
            ShowUpdate(release);
            ShowPhase(phase);
        }
        catch (Exception e)
        {
            updating = null;
            updateText.Text = $"The Builder couldn't update itself ({e.Message}). Download the new Builder from GitHub by hand.";
            updateText.ForeColor = Orange;
            updateButton.Text = "Update and restart";
            ShowPhase(phase);
        }
    }

    bool fitting;

    void FitWrapping()
    {
        if (fitting || IsDisposed) return;
        fitting = true;
        try
        {
            var changed = false;
            foreach (var l in wrapping)
            {
                if (l.Parent is not TableLayoutPanel t || !l.Visible) continue;
                var widths = t.GetColumnWidths();
                if (widths.Length == 0) continue;
                // the cell the table placed it in (GetColumn is -1 for controls added without one)
                var pos = t.GetPositionFromControl(l);
                int col = Math.Clamp(pos.Column, 0, widths.Length - 1), span = Math.Max(1, t.GetColumnSpan(l)), w = 0;
                for (int i = col; i < Math.Min(widths.Length, col + span); i++) w += widths[i];
                w = Math.Max(80, w - l.Margin.Horizontal);
                if (l.MaximumSize.Width != w)
                {
                    l.MaximumSize = new Size(w, 0);
                    changed = true;
                }
            }
            if (changed) PerformLayout();
        }
        finally
        {
            fitting = false;
        }
    }

    // MARK: game

    void ChooseFolder()
    {
        using var d = new FolderBrowserDialog
        {
            Description = $"Choose the \"{Game.FolderName}\" folder (the one with ff7 inside)",
            UseDescriptionForTitle = true,
            ShowNewFolderButton = false,
        };
        if (gameFolder != null && Directory.Exists(gameFolder)) d.InitialDirectory = gameFolder;
        if (d.ShowDialog(this) == DialogResult.OK) SetGame(d.SelectedPath);
    }

    void SetGame(string folder)
    {
        gameFolder = folder;
        gameRoot = null;
        if (phase == Phase.Failed) ShowPhase(Phase.Idle);   // a new game: the last failure no longer applies
        RefreshGame(null);
        Task.Run(() => Game.Check(folder)).ContinueWith(t =>
        {
            if (gameFolder != folder) return;
            var r = t.Result;
            gameRoot = r.Root;
            if (r.Root != null) Parts.SavedGame = r.Root;
            RefreshGame(r);
        }, TaskScheduler.FromCurrentSynchronizationContext());
    }

    void RefreshGame(Game.Result? r)
    {
        if (gameFolder == null)
            Status(Gray, $"Install FINAL FANTASY VII from Steam on this PC, or choose your \"{Game.FolderName}\" folder");
        else if (r == null)
            Status(Gray, "Checking…");
        else if (r.Root != null)
            Status(Green, "FINAL FANTASY VII, the 2026 Steam re-release: game program checked");
        else
            Status(Orange, r.Problem!);
        gamePath.Text = gameRoot ?? gameFolder ?? "";
        gamePath.Visible = gameFolder != null;
        UpdateButtons();
    }

    void Status(Color c, string text)
    {
        gameStatus.ForeColor = c;
        gameStatus.Text = text;
    }

    // MARK: build

    void SaveAs()
    {
        using var d = new SaveFileDialog
        {
            FileName = "FF7Recomp.ipa",
            Filter = "iOS app (*.ipa)|*.ipa",
            DefaultExt = "ipa",
            AddExtension = true,
            OverwritePrompt = true,
            InitialDirectory = output != null ? Path.GetDirectoryName(output) : Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory),
        };
        if (d.ShowDialog(this) == DialogResult.OK) Build(d.FileName);
    }

    void Build(string to)
    {
        if (gameRoot == null || !Parts.Complete) return;
        output = to;
        log.Clear();
        stepLabel.Text = "Starting";
        progress.Value = 0;
        percentLabel.Text = "0 %";
        ShowPhase(Phase.Building);
        run = new BuildRun(gameRoot, to,
            line => BeginInvoke(() => OnLine(line)),
            code => BeginInvoke(() => Finished(code)));
        try
        {
            run.Start();
        }
        catch (Exception e)
        {
            run = null;
            Fail($"Cannot run the Builder's Python ({Parts.Python}): {e.Message}");
        }
    }

    void OnLine(string line)
    {
        if (line.StartsWith("STEP "))
        {
            var rest = line[5..];
            var sp = rest.IndexOf(' ');
            stepLabel.Text = sp >= 0 ? rest[(sp + 1)..] : rest;
            Log("— " + stepLabel.Text);
        }
        else if (line.StartsWith("PROGRESS "))
        {
            if (double.TryParse(line[9..], System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture, out var f))
                SetProgress(f);
        }
        else if (line.StartsWith("ERROR "))
        {
            Log(line);
            if (phase == Phase.Building) Fail(line[6..]);
        }
        else if (line.StartsWith("DONE "))
            SetProgress(1);
        else if (line.Length > 0)
            Log(line);
    }

    void Finished(int code)
    {
        run = null;
        if (phase != Phase.Building) return;
        if (code == 0) ShowPhase(Phase.Done);
        else Fail($"The build stopped (exit {code}). Show log for what happened.");
    }

    void Stop()
    {
        run?.Stop();
        run = null;
        if (output != null)
        {
            var part = output + ".part";   // build_ipa.py writes the IPA there, then renames it
            Task.Run(async () =>
            {
                for (int i = 0; i < 20 && File.Exists(part); i++)
                {
                    try { File.Delete(part); } catch { await Task.Delay(250); }
                }
            });
        }
        Fail("Stopped. Build again to go on: what was done is kept.");
    }

    void Fail(string message)
    {
        info.Text = message;
        ShowPhase(Phase.Failed);
    }

    void SetProgress(double f)
    {
        f = Math.Clamp(f, 0, 1);
        progress.Value = (int)Math.Round(f * 1000);
        percentLabel.Text = $"{(int)Math.Round(f * 100)} %";
    }

    void Log(string line)
    {
        log.AppendText(line + Environment.NewLine);
    }

    void ShowPhase(Phase p)
    {
        phase = p;
        SuspendLayout();
        headline.Visible = p is Phase.Done or Phase.Failed;
        progressRow.Visible = p == Phase.Building;
        outPath.Visible = p == Phase.Done;
        showFile.Visible = p == Phase.Done;
        switch (p)
        {
            case Phase.Idle:
                info.ForeColor = Gray;
                info.Text = "The first build takes a few minutes (lifting and compiling the game) and needs about 5 GB free. The IPA is about 3 GB.";
                break;
            case Phase.Building:
                info.ForeColor = Gray;
                info.Text = "You can keep using your PC. Stop keeps what was done, so the next build goes on from there.";
                break;
            case Phase.Done:
                headline.Text = $"✓  {Path.GetFileName(output) ?? "FF7Recomp.ipa"} is ready";
                headline.ForeColor = Green;
                outPath.Text = output ?? "";
                info.ForeColor = SystemColors.ControlText;
                info.Text = "Sign it and install it on your iPhone or iPad (Sideloadly, AltStore…), keeping the extended virtual addressing entitlement. Open FF7Recomp: it confirms your game files and Play starts the game. Mods unlock once the files are confirmed.";
                break;
            case Phase.Failed:
                headline.Text = "⚠  The build did not finish";
                headline.ForeColor = Orange;
                info.ForeColor = SystemColors.ControlText;
                break;
        }
        ResumeLayout(true);
        UpdateButtons();
    }

    void UpdateButtons()
    {
        var building = phase == Phase.Building;
        if (updating == null) updateButton.Enabled = !building;
        build.Visible = !building;
        stop.Visible = building;
        build.Enabled = !building && gameRoot != null && Parts.Complete;
        choose.Enabled = !building;
    }

    void OnClosing(object? sender, FormClosingEventArgs e)
    {
        if (phase != Phase.Building) return;
        var answer = MessageBox.Show(this, "A build is running. Stop it and quit? What was done is kept for the next build.",
            "FF7Recomp Builder", MessageBoxButtons.OKCancel, MessageBoxIcon.Warning);
        if (answer != DialogResult.OK) { e.Cancel = true; return; }
        run?.Stop();
    }

    // MARK: layout helpers

    static TableLayoutPanel Table(int columns)
    {
        var t = new TableLayoutPanel
        {
            ColumnCount = columns, AutoSize = true, AutoSizeMode = AutoSizeMode.GrowAndShrink, Dock = DockStyle.Fill,
            Margin = new Padding(0), Padding = new Padding(0),
        };
        for (int i = 0; i < columns; i++) t.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100f / columns));
        return t;
    }

    /// A label that wraps to its cell's width.
    static Label Wrap(string text, bool mono = false)
    {
        var l = new Label { Text = text, AutoSize = true, Dock = DockStyle.Fill, Margin = new Padding(3, 3, 3, 3) };
        if (mono) l.Font = new Font("Consolas", 8.5f);
        wrapping.Add(l);
        return l;
    }

    static Label Heading(string text) =>
        new() { Text = text, AutoSize = true, Font = new Font("Segoe UI", 9.75f, FontStyle.Bold), Margin = new Padding(3, 3, 3, 3) };

    static GroupBox Group(Control content)
    {
        var box = new GroupBox
        {
            AutoSize = true, AutoSizeMode = AutoSizeMode.GrowAndShrink, Dock = DockStyle.Fill,
            Padding = new Padding(10, 8, 10, 10), Margin = new Padding(0, 0, 0, 12),
        };
        box.Controls.Add(content);
        return box;
    }
}
