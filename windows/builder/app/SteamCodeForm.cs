using QRCoder;

namespace FF7RecompBuilder;

/// "Steam Cloud Sync and Achievements Login…", as on the Mac (SteamCodeView.swift): signs the Builder
/// in to Steam if it isn't yet (a QR code scanned in the Steam app), then shows the code FF7Recomp
/// on the iPhone scans to sign in with the same account (Settings › Steam achievements › Scan the
/// Code from the Builder).
sealed class SteamCodeForm : Form
{
    static readonly Color Orange = Color.FromArgb(0xB3, 0x50, 0x00);

    SteamSignIn? signIn;
    readonly Label lead;
    /// a sign-in Windows refused to keep: it works until this window closes
    SteamAccount? unsaved;

    readonly QrBox qr = new() { Margin = new Padding(3, 3, 18, 3) };
    readonly Label heading = new() { AutoSize = true, Font = new Font("Segoe UI", 10.5f, FontStyle.Bold), Margin = new Padding(3, 3, 3, 6) };
    readonly Label body = Text2();
    readonly Label warning = Text2();
    readonly Label waiting = Text2();
    readonly ProgressBar spinner = new() { Style = ProgressBarStyle.Marquee, Width = 120, Height = 10, Margin = new Padding(3, 8, 3, 3) };
    readonly Button newCode = new() { Text = "New Code", AutoSize = true };
    readonly Button signInButton = new() { Text = "Sign In to Steam", AutoSize = true, Padding = new Padding(8, 3, 8, 3) };
    readonly Button signOut = new() { Text = "Sign Out of Steam", AutoSize = true, Padding = new Padding(8, 3, 8, 3) };
    readonly Button stopButton = new() { Text = "Stop", AutoSize = true, Padding = new Padding(8, 3, 8, 3) };
    readonly Button done = new() { Text = "Done", AutoSize = true, Padding = new Padding(8, 3, 8, 3), DialogResult = DialogResult.OK };
    readonly TableLayoutPanel side = new() { ColumnCount = 1, AutoSize = true, Dock = DockStyle.Fill, Margin = new Padding(0) };

    public SteamCodeForm()
    {
        Text = "Steam Cloud and Achievements";
        Font = new Font("Segoe UI", 9f);
        AutoScaleMode = AutoScaleMode.Dpi;
        AutoScaleDimensions = new SizeF(96f, 96f);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = MinimizeBox = false;
        ShowInTaskbar = false;
        StartPosition = FormStartPosition.CenterParent;
        ClientSize = new Size(700, 460);
        AcceptButton = done;
        CancelButton = done;

        var root = new TableLayoutPanel { ColumnCount = 1, Dock = DockStyle.Fill, Padding = new Padding(20) };
        root.RowCount = 4;
        root.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        root.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        root.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        root.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        Controls.Add(root);

        root.Controls.Add(new Label { Text = "Steam Cloud and Achievements on Your iPhone", AutoSize = true, Font = new Font("Segoe UI", 15f, FontStyle.Bold) }, 0, 0);
        lead = Text2();
        lead.ForeColor = SystemColors.GrayText;
        lead.Text = "FF7Recomp on your iPhone can sync your saves with Steam Cloud and unlock your FF7 achievements on your Steam account. It signs in with this code, using the Builder's Steam sign-in: no password, no second phone.";
        lead.Margin = new Padding(3, 0, 3, 14);
        root.Controls.Add(lead, 0, 1);

        var middle = new TableLayoutPanel { ColumnCount = 2, Dock = DockStyle.Fill, Margin = new Padding(0) };
        middle.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        middle.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        middle.Controls.Add(qr, 0, 0);
        side.Controls.Add(heading, 0, 0);
        side.Controls.Add(body, 0, 1);
        side.Controls.Add(warning, 0, 2);
        side.Controls.Add(waiting, 0, 3);
        side.Controls.Add(spinner, 0, 4);
        side.Controls.Add(newCode, 0, 5);
        middle.Controls.Add(side, 1, 0);
        root.Controls.Add(middle, 0, 2);

        var buttons = new FlowLayoutPanel { FlowDirection = FlowDirection.RightToLeft, AutoSize = true, Dock = DockStyle.Fill, WrapContents = false, Margin = new Padding(0) };
        buttons.Controls.AddRange(new Control[] { done, stopButton, signInButton, signOut });
        root.Controls.Add(buttons, 0, 3);

        warning.ForeColor = Orange;
        warning.Text = "It carries your Steam sign-in: don't photograph it or show it to anyone.";
        signInButton.Click += async (_, _) => await SignIn();
        stopButton.Click += (_, _) => signIn?.Stop();
        newCode.Click += (_, _) => ShowCode();
        signOut.Click += (_, _) =>
        {
            if (MessageBox.Show(this, "Sign the Builder out of Steam? FF7Recomp on your iPhone stays signed in.", "Steam Cloud and Achievements",
                    MessageBoxButtons.OKCancel, MessageBoxIcon.Question) != DialogResult.OK) return;
            SteamAccountStore.Clear();
            unsaved = null;
            ShowCode();
        };
        FormClosing += (_, _) => signIn?.Dispose();
        Resize += (_, _) => Fit();
        Shown += (_, _) => Fit();

        ShowCode();
    }

    static Label Text2() => new() { AutoSize = true, Margin = new Padding(3, 3, 3, 6) };

    void Fit()
    {
        // the text column's width, so the labels wrap (see MainForm.FitWrapping)
        var w = Math.Max(160, ClientSize.Width - Padding.Horizontal - LogicalToDeviceUnits(40) - (qr.Visible ? qr.Width + qr.Margin.Horizontal : 0) - 12);
        foreach (var l in new[] { body, warning, waiting, heading }) l.MaximumSize = new Size(w, 0);
        lead.MaximumSize = new Size(Math.Max(160, ClientSize.Width - LogicalToDeviceUnits(46)), 0);
        PerformLayout();
    }

    /// Signed in: the code for the iPhone. Not yet: what signing in is, and its button.
    void ShowCode()
    {
        var account = SteamAccountStore.Load() ?? unsaved;
        Running(false);
        if (account != null)
        {
            qr.Text = SteamHandoff.Code(account);
            qr.Target = 260;
            qr.Visible = true;
            heading.Text = $"Signed in to Steam as {account.AccountName}";
            heading.ForeColor = SystemColors.ControlText;
            body.Text = "On the iPhone: FF7Recomp › Settings › Achievements › Scan the Code from the Builder, then point the camera here. The code works for 10 minutes."
                + (account == unsaved ? "\n\nWindows didn't keep this sign-in, so next time you open the Builder you'll scan the Steam QR code again." : "");
            warning.Visible = true;
            newCode.Visible = true;
            signOut.Visible = true;
            signInButton.Visible = false;
        }
        else
        {
            qr.Visible = false;
            heading.Text = "Not signed in to Steam yet";
            heading.ForeColor = SystemColors.ControlText;
            body.Text = "You sign in once by scanning a QR code with the Steam app on your phone; you never type your Steam password into FF7Recomp.";
            warning.Visible = false;
            newCode.Visible = false;
            signOut.Visible = false;
            signInButton.Visible = true;
        }
        Fit();
    }

    void Running(bool on)
    {
        waiting.Visible = on;
        spinner.Visible = on;
        stopButton.Visible = on;
        if (on)
        {
            signInButton.Visible = false;
            signOut.Visible = false;
            newCode.Visible = false;
            warning.Visible = false;
        }
    }

    async Task SignIn()
    {
        signIn?.Dispose();
        signIn = new SteamSignIn();
        Running(true);
        qr.Visible = false;
        heading.Text = "";
        body.Text = "";
        waiting.Text = "Connecting to Steam…";
        Fit();
        try
        {
            var account = await signIn.RunAsync(
                status => BeginInvoke(() =>
                {
                    qr.Visible = false;
                    heading.Text = "";
                    body.Text = "";
                    waiting.Text = status;
                    Fit();
                }),
                url => BeginInvoke(() =>
                {
                    qr.Text = url;
                    qr.Target = 220;
                    qr.Visible = true;
                    heading.Text = "First, sign the Builder in to Steam";
                    body.Text = "In the Steam app on your phone: Steam Guard › Scan a QR code, then approve FF7Recomp Builder. The code changes every so often; scan the one shown.";
                    waiting.Text = "Waiting for your approval…";
                    Fit();
                }));
            unsaved = SteamAccountStore.Save(account) ? null : account;
            ShowCode();
        }
        catch (OperationCanceledException)
        {
            ShowCode();
        }
        catch (Exception e)
        {
            Running(false);
            qr.Visible = false;
            heading.Text = "⚠  The sign-in did not finish";
            heading.ForeColor = Orange;
            body.Text = e is SteamFailure ? e.Message : $"{e.GetType().Name}: {e.Message}";
            signInButton.Visible = true;
            Fit();
        }
        finally
        {
            signIn?.Dispose();
            signIn = null;
        }
    }

}

/// A QR code drawn module by module, sharp at any display scale.
sealed class QrBox : Control
{
    bool[,] modules = new bool[0, 0];
    string code = "";
    int target = 240;

    public QrBox()
    {
        DoubleBuffered = true;
        BackColor = Color.White;
        AccessibleName = "Steam sign-in QR code";
    }

    /// About how big the code is drawn, in 96-dpi pixels (whole pixels per module, at least 2).
    [System.ComponentModel.DesignerSerializationVisibility(System.ComponentModel.DesignerSerializationVisibility.Hidden)]
    public int Target
    {
        get => target;
        set { target = value; Resize(); }
    }

    public override string Text
    {
        get => code;
#pragma warning disable CS8765
        set
#pragma warning restore CS8765
        {
            code = value ?? "";
            using var gen = new QRCodeGenerator();
            using var data = gen.CreateQrCode(code, QRCodeGenerator.ECCLevel.M);
            var m = data.ModuleMatrix;   // includes the quiet zone
            modules = new bool[m.Count, m.Count];
            for (int y = 0; y < m.Count; y++)
                for (int x = 0; x < m.Count; x++)
                    modules[x, y] = m[y][x];
            Resize();
            Invalidate();
        }
    }

    new void Resize()
    {
        var n = modules.GetLength(0);
        if (n == 0) return;
        var px = Math.Max(2, LogicalToDeviceUnits(target) / n);
        Size = new Size(n * px, n * px);
        Invalidate();
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        var n = modules.GetLength(0);
        if (n == 0) return;
        var px = Math.Max(1, Math.Min(Width, Height) / n);
        e.Graphics.Clear(Color.White);
        for (int y = 0; y < n; y++)
            for (int x = 0; x < n; x++)
                if (modules[x, y]) e.Graphics.FillRectangle(Brushes.Black, x * px, y * px, px, px);
    }
}
