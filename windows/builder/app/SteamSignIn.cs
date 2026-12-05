using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using SteamKit2;
using SteamKit2.Authentication;

namespace FF7RecompBuilder;

/// The player's Steam sign-in, as the Mac Builder's (mac/builder/Sources/Steam/SteamLogin.swift):
/// a QR code approved in the Steam mobile app (no password is typed here). Steam answers with a
/// refresh token, kept with Windows' data protection for this Windows user only.
sealed record SteamAccount(string AccountName, string RefreshToken);

static class SteamAccountStore
{
    static string FilePath => Path.Combine(Parts.Data, "steam-sign-in.dat");
    static readonly byte[] Entropy = Encoding.UTF8.GetBytes("FF7Recomp Builder Steam sign-in");

    sealed record Stored(string accountName, string refreshToken);

    public static SteamAccount? Load()
    {
        try
        {
            if (!File.Exists(FilePath)) return null;
            var data = ProtectedData.Unprotect(File.ReadAllBytes(FilePath), Entropy, DataProtectionScope.CurrentUser);
            var s = JsonSerializer.Deserialize<Stored>(data);
            return s is { accountName.Length: > 0, refreshToken.Length: > 0 } ? new(s.accountName, s.refreshToken) : null;
        }
        catch { return null; }
    }

    /// false when the sign-in could not be kept (it still works until the Builder quits)
    public static bool Save(SteamAccount a)
    {
        try
        {
            Directory.CreateDirectory(Parts.Data);
            var data = JsonSerializer.SerializeToUtf8Bytes(new Stored(a.AccountName, a.RefreshToken));
            var tmp = FilePath + ".part";
            File.WriteAllBytes(tmp, ProtectedData.Protect(data, Entropy, DataProtectionScope.CurrentUser));
            File.Move(tmp, FilePath, overwrite: true);
            return true;
        }
        catch { return false; }
    }

    public static void Clear()
    {
        try { File.Delete(FilePath); } catch { }
    }
}

/// Bringing the Builder's Steam sign-in to FF7Recomp on the iPhone (SteamHandoff.swift): the
/// Builder shows it as a QR code and the iPhone app scans it. Never put in the IPA. The code holds
/// the account name and the refresh token, and stops being accepted ten minutes after it was shown.
static class SteamHandoff
{
    const string Prefix = "FF7RECOMP-STEAM1:";
    const double Lifetime = 600;

    public static string Code(SteamAccount a)
    {
        var x = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds() / 1000.0 + Lifetime;
        var json = JsonSerializer.SerializeToUtf8Bytes(new Dictionary<string, object> { ["a"] = a.AccountName, ["t"] = a.RefreshToken, ["x"] = x });
        return Prefix + Convert.ToBase64String(json);
    }
}

/// One sign-in with the QR code, over SteamKit2: connect, show Steam's challenge as a QR code
/// until the player approves it in the Steam app, then log on once with the new refresh token
/// (as the Mac Builder does) and disconnect.
sealed class SteamSignIn : IDisposable
{
    /// Our own logon id, so a Steam client running on this PC stays signed in (the Mac Builder
    /// uses 0x0F7FB11D, the iPhone app 0x0F7F105E).
    const uint LoginID = 0x0F7F_B11E;

    readonly SteamClient client = new();
    readonly CallbackManager callbacks;
    readonly SteamUser user;
    readonly CancellationTokenSource stop = new();
    TaskCompletionSource connected = new(TaskCreationOptions.RunContinuationsAsynchronously);
    TaskCompletionSource<EResult> loggedOn = new(TaskCreationOptions.RunContinuationsAsynchronously);
    /// Completed once the disconnect callback for the current connection has run, so a reconnect
    /// can wait for it: otherwise a late callback would fail the new connection's `connected`.
    TaskCompletionSource disconnected = new(TaskCreationOptions.RunContinuationsAsynchronously);
    Thread? pump;

    public static string DeviceName => "FF7Recomp Builder on " + Environment.MachineName;

    public SteamSignIn()
    {
        callbacks = new CallbackManager(client);
        user = client.GetHandler<SteamUser>()!;
        callbacks.Subscribe<SteamClient.ConnectedCallback>(_ => connected.TrySetResult());
        callbacks.Subscribe<SteamClient.DisconnectedCallback>(_ =>
        {
            connected.TrySetException(new SteamFailure("Steam closed the connection."));
            loggedOn.TrySetException(new SteamFailure("Steam closed the connection."));
            disconnected.TrySetResult();
        });
        callbacks.Subscribe<SteamUser.LoggedOnCallback>(cb => loggedOn.TrySetResult(cb.Result));
    }

    public async Task<SteamAccount> RunAsync(Action<string> status, Action<string> showQR)
    {
        var ct = stop.Token;
        pump = new Thread(() =>
        {
            while (!stop.IsCancellationRequested) callbacks.RunWaitCallbacks(TimeSpan.FromMilliseconds(250));
        }) { IsBackground = true, Name = "Steam" };
        pump.Start();

        status("Connecting to Steam…");
        await Connect(ct);
        AuthPollResult? result = null;
        for (int sessions = 0, reconnects = 0; result == null; )
        {
            var session = await client.Authentication.BeginAuthSessionViaQRAsync(new AuthSessionDetails
            {
                DeviceFriendlyName = DeviceName,
                PlatformType = SteamKit2.Internal.EAuthTokenPlatformType.k_EAuthTokenPlatformType_SteamClient,
                ClientOSType = EOSType.Win11,
                WebsiteID = "Client",
            });
            showQR(session.ChallengeURL);
            session.ChallengeURLChanged = () => showQR(session.ChallengeURL);
            while (true)
            {
                try
                {
                    result = await session.PollingWaitForResultAsync(ct);
                    break;
                }
                catch (AuthenticationException e) when (!ct.IsCancellationRequested
                    && e.Result is EResult.FileNotFound or EResult.Expired && ++sessions < 6)
                {
                    // nobody approved it in time (about 15 minutes): a new code
                    break;
                }
                catch (AuthenticationException e) when (e.Result is EResult.FileNotFound or EResult.Expired)
                {
                    throw new SteamFailure("The QR code expired before it was approved. Click Sign In to Steam for a new one.");
                }
                catch (Exception) when (!ct.IsCancellationRequested && !client.IsConnected && reconnects++ < 20)
                {
                    // Steam drops a connection that has not signed in after about a minute; the
                    // sign-in goes on over a new one. The old connection's disconnect callback
                    // runs on the callback thread, maybe after this catch: wait for it first, so
                    // it can't fail the new connection.
                    try { await disconnected.Task.WaitAsync(TimeSpan.FromSeconds(5), ct); }
                    catch (TimeoutException) { }
                    await Connect(ct);
                }
            }
        }

        var account = new SteamAccount(result.AccountName, result.RefreshToken);

        status("Signing in to Steam…");
        loggedOn = new(TaskCreationOptions.RunContinuationsAsynchronously);
        user.LogOn(new SteamUser.LogOnDetails
        {
            Username = account.AccountName,
            AccessToken = account.RefreshToken,
            LoginID = LoginID,
            ShouldRememberPassword = true,
        });
        var r = await loggedOn.Task.WaitAsync(TimeSpan.FromSeconds(30), ct);
        if (r != EResult.OK) throw new SteamFailure($"Steam refused the sign-in ({r}).");
        user.LogOff();
        return account;
    }

    async Task Connect(CancellationToken ct)
    {
        connected = new(TaskCreationOptions.RunContinuationsAsynchronously);
        disconnected = new(TaskCreationOptions.RunContinuationsAsynchronously);
        client.Connect();
        try
        {
            await connected.Task.WaitAsync(TimeSpan.FromSeconds(30), ct);
        }
        catch (TimeoutException)
        {
            throw new SteamFailure("Steam didn't answer. Check this PC's internet connection and try again.");
        }
    }

    public void Stop() => stop.Cancel();

    public void Dispose()
    {
        stop.Cancel();
        try { client.Disconnect(); } catch { }
    }
}

sealed class SteamFailure(string message) : Exception(message);
