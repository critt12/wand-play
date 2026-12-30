# Wand Play - Kinect helper for Windows (Xbox 360 Kinect + Kinect for Windows SDK 1.8)
#
# What it does:
#   - reads the Kinect's infrared picture (the wand tip shines in the Kinect's own infrared light), its depth picture
#     (who is a person, and how far away) and its body tracking, and sends them to the game over this PC's own network
#   - serves the game itself at http://localhost:8080/?kinect=1 (fetched from the website, and kept on this PC so the
#     game still starts when the internet is down)
#   - locks onto one player, tilts the Kinect so that player fits in the picture, and warns about sunlight
# Nothing from the Kinect is ever saved: the pictures only go to the game, live.
#
# Start it with "Play Wand Play.bat" (opens the game full screen on this PC), start-kinect.bat (helper only)
# or start-kinect-ipad.bat (to play on the iPad over Wi-Fi).
# Options: -Port 8080  -Lan (allow the iPad on the same Wi-Fi; needs Run as administrator)
#          -Open (open the game full screen in Edge or Chrome once the helper is running)
#          -Flip (mirror the picture left-right)  -Gain 0.3 (fixed infrared brightness instead of automatic)
#          -Tilt 10 (set the Kinect's motor to this angle, -27 to 27, and leave it there; turns off automatic aiming)
#          -NoAutoTilt (never move the motor)  -NoLock (let the Kinect pick who to track, as it does by itself)
#          -Demo (a pretend Kinect: tries everything except the sensor itself, no Kinect or Kinect software needed)
#          -GrownUpWand (when a child and a grown-up are both in view, do not hand the wand to the shorter player)

param([int]$Port = 8080, [switch]$Lan, [switch]$Open, [switch]$Flip, [double]$Gain = 0, [int]$Tilt = 999,
      [switch]$NoAutoTilt, [switch]$NoLock, [switch]$Demo, [switch]$GrownUpWand)

$ErrorActionPreference = 'Stop'
$Host.UI.RawUI.WindowTitle = 'Wand Play - Kinect helper (keep this open while playing)'
$dll = Join-Path ${env:ProgramFiles} 'Microsoft SDKs\Kinect\v1.8\Assemblies\Microsoft.Kinect.dll'
if (-not $Demo -and -not (Test-Path $dll)) {
  Write-Host ''
  Write-Host 'The Kinect for Windows SDK v1.8 is not installed.' -ForegroundColor Red
  Write-Host 'Install "Kinect for Windows SDK v1.8" from Microsoft (the SDK, not only the Runtime),'
  Write-Host 'restart the PC, then start this again. check-kinect.bat explains each step.'
  exit 1
}

$src = @'
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Net;
using System.Net.WebSockets;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Kinect;

public class WandKinect
{
    public static string Site = "https://critt12.github.io/wand-play";
    // v45: the game comes straight from the repository (new fixes arrive within minutes, even when the website is slow to update)
    public static string Raw = "https://raw.githubusercontent.com/critt12/wand-play/main";
    public static string CacheDir = "";
    public static int Port = 8080;
    public static bool Lan = false;
    public static bool Flip = false;
    public static double FixedGain = 0;
    public static int Tilt = 999;
    public static bool AutoTilt = true;
    public static bool Lock = true;
    public static bool Demo = false;

    class Client { public WebSocket Ws; public int Busy; }

    const int W = 320, H = 240, MW = 160, MH = 120;
    static KinectSensor sensor;
    static HttpListener listener;
    static readonly object lk = new object();
    static readonly List<Client> clients = new List<Client>();
    static byte[] raw;
    static DepthImagePixel[] dpx;
    static Skeleton[] skels;
    static readonly int[] pool = new int[W * H];
    static readonly bool[] hot = new bool[W * H];
    static double gain = 0.25, sun = 0;
    static readonly int[] hist = new int[1024];
    static int irCount, irRate, people;
    static bool bodyNow; static double nearZ = 9;
    static DateTime rateAt = DateTime.Now;
    static volatile bool running;
    static volatile bool online = true;
    public static string LastError = "";
    public const int Version = 45;   // the game warns when the helper is older than it expects
    public static string LogPath = "";
    static string lastLogged = "";
    // a short text log for troubleshooting (never pictures): what went wrong and when the Kinect came and went
    public static void Log(string m)
    {
        if (LogPath.Length == 0 || m == null || m == lastLogged) return;
        lastLogged = m;
        try
        {
            FileInfo fi = new FileInfo(LogPath);
            if (fi.Exists && fi.Length > 200000) File.Delete(LogPath);
            File.AppendAllText(LogPath, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "  " + m + Environment.NewLine);
        }
        catch (Exception) { }
    }
    // keep Windows from sleeping or starting the screen saver while the game is played (called every 2 s)
    [System.Runtime.InteropServices.DllImport("kernel32.dll")] static extern uint SetThreadExecutionState(uint f);
    // only while someone has been in view in the last 10 minutes: a forgotten helper lets the PC and TV sleep
    static DateTime personAt = DateTime.Now;
    public static void Awake() { if ((DateTime.Now - personAt).TotalMinutes > 10) return; try { SetThreadExecutionState(0x00000001 | 0x00000002); } catch (Exception) { } }

    // the player the game follows (locked by the Kinect's tracking id), and a second player for "Hands play"
    static int lockId, otherId, chosenA = -1, chosenB = -1, wandIndex = -1;
    static DateTime lockSeen = DateTime.MinValue;
    static volatile bool swapReq;
    // the child holds the wand: when two people are tracked, the clearly shorter one becomes the wand player
    // (unless a grown-up chose with "Switch wand player", or the helper was started with -GrownUpWand)
    public static bool KidFirst = true;
    static bool manualPick, kidHas; static int kidVotes;

    // automatic aiming of the Kinect's motor
    static volatile bool tilting;
    static int tiltNow = 0, tiltMoves, tiltGood;
    static DateTime tiltAt = DateTime.MinValue, aimUntil = DateTime.MinValue;

    // unplug / replug: the Kinect is picked up again by itself (a bumped cable, Windows resetting the USB port)
    static readonly object slk = new object();
    static DateTime lastFrameAt = DateTime.MinValue;
    static int reconnects;
    static string why = "";

    // how bright the real wand tip is: learned from the brightest small spot within wand reach of the player's hands
    static readonly int[] hpx = new int[4], hpy = new int[4], hpr = new int[4];
    static int hpn, hotLvl = 980;
    static double tipPeak; static bool tipSeen;

    public static string Start()
    {
        ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
        if (CacheDir.Length > 0) { try { Directory.CreateDirectory(CacheDir); } catch (Exception) { CacheDir = ""; } }
        listener = new HttpListener();
        listener.Prefixes.Add(Lan ? "http://+:" + Port + "/" : "http://localhost:" + Port + "/");
        try { listener.Start(); }
        catch (HttpListenerException) { return "PORT_BUSY"; }
        running = true;
        Task.Run(() => Serve());
        KinectSensor.KinectSensors.StatusChanged += OnStatus;
        TryStart();
        Task.Run(() => Watch());
        return "";
    }

    // what is wrong when no Kinect is running (empty when it runs)
    public static string Waiting()
    {
        if (sensor != null) return "";
        if (KinectSensor.KinectSensors.Count == 0) return "No Kinect plugged in: check the USB cable and that the adapter's power plug is in the wall. Run check-kinect.bat for a full check.";
        var sb = new StringBuilder();
        foreach (KinectSensor k in KinectSensor.KinectSensors) sb.Append("Kinect: " + Explain(k.Status) + ". ");
        return sb.ToString().Trim();
    }

    static void TryStart()
    {
        lock (slk)
        {
            if (sensor != null) return;
            foreach (KinectSensor k in KinectSensor.KinectSensors)
                if (k.Status == KinectStatus.Connected) { StartSensor(k); if (sensor != null) break; }
        }
    }

    static void StartSensor(KinectSensor k)
    {
        try
        {
            // the infrared picture comes through the colour stream (no colour picture at the same time); depth gives who is a person
            k.ColorStream.Enable(ColorImageFormat.InfraredResolution640x480Fps30);
            k.DepthStream.Enable(DepthImageFormat.Resolution320x240Fps30);
            // the Kinect's own joint smoothing, set light: steadier joints with almost no added delay (it predicts half a frame ahead)
            var sp = new TransformSmoothParameters();
            sp.Smoothing = 0.4f; sp.Correction = 0.5f; sp.Prediction = 0.5f; sp.JitterRadius = 0.05f; sp.MaxDeviationRadius = 0.04f;
            k.SkeletonStream.Enable(sp);
            if (Lock) k.SkeletonStream.AppChoosesSkeletons = true;
            skels = new Skeleton[k.SkeletonStream.FrameSkeletonArrayLength];
            lockId = 0; otherId = 0; chosenA = -1; chosenB = -1; wandIndex = -1; lockSeen = DateTime.MinValue;
            k.AllFramesReady -= OnFrames;
            k.AllFramesReady += OnFrames;
            sensor = k;
            lastFrameAt = DateTime.Now;
            k.Start();
            try { tiltNow = k.ElevationAngle; } catch (Exception) { }
            if (Tilt >= -27 && Tilt <= 27) { AutoTilt = false; SetTilt(Tilt); }
        }
        catch (Exception ex)
        {
            LastError = "starting the Kinect: " + ex.Message; Log(LastError);
            try { k.AllFramesReady -= OnFrames; k.Stop(); } catch (Exception) { }
            sensor = null;
        }
    }

    static void StopSensor()
    {
        KinectSensor k = sensor;
        sensor = null; bodyNow = false; people = 0; wandIndex = -1; hpn = 0;
        if (k == null) return;
        try { k.AllFramesReady -= OnFrames; } catch (Exception) { }
        try { k.Stop(); } catch (Exception) { }
    }

    static void OnStatus(object s, StatusChangedEventArgs e)
    {
        lock (slk)
        {
            if (sensor != null && e.Sensor == sensor && e.Status != KinectStatus.Connected) StopSensor();
            Log("Kinect status: " + Explain(e.Status));
            if (sensor == null && e.Status == KinectStatus.Connected) { StartSensor(e.Sensor); if (sensor != null) reconnects++; }
        }
    }

    // once a second: tell the game what is wrong while there is no Kinect picture; restart a Kinect that has stopped sending
    static void Watch()
    {
        while (running)
        {
            Thread.Sleep(1000);
            try
            {
                if (sensor != null && (DateTime.Now - lastFrameAt).TotalSeconds > 5)
                {
                    LastError = "the Kinect stopped sending pictures: restarting it"; Log(LastError);
                    lock (slk) { StopSensor(); }
                }
                if (sensor == null) TryStart();
                if (sensor == null || (DateTime.Now - lastFrameAt).TotalSeconds > 2)
                {
                    why = Waiting();
                    long t = (long)(DateTime.UtcNow - new DateTime(1970, 1, 1)).TotalMilliseconds;
                    string msg = "{\"t\":" + t + ",\"v\":" + Version + ",\"j\":null,\"kin\":0,\"why\":\"" + Json(why.Length > 0 ? why : "The Kinect is starting.") + "\"" + (Demo ? ",\"demo\":1" : "") + "}";
                    Broadcast(null, null, msg);
                }
                else why = "";
            }
            catch (Exception ex) { LastError = ex.Message; }
        }
    }

    static void Forget(Task t) { }

    static string Json(string v) { return v.Replace("\\", "\\\\").Replace("\"", "\\\""); }

    public static string Explain(KinectStatus s)
    {
        switch (s)
        {
            case KinectStatus.NotPowered: return "no power: plug the adapter's power brick into the wall";
            case KinectStatus.InsufficientBandwidth: return "the USB port is too busy: use a USB port on the back of the PC, not a hub, with nothing else on it";
            case KinectStatus.Initializing: return "still starting, wait a few seconds";
            case KinectStatus.NotReady: return "the driver is not ready: unplug the Kinect's USB, wait 10 seconds, plug it back in";
            case KinectStatus.Error: return "the Kinect reported an error: unplug USB and power for 10 seconds";
            case KinectStatus.Disconnected: return "its USB cable came out (or Windows reset the USB port)";
            default: return s.ToString();
        }
    }

    public static void Stop()
    {
        running = false;
        try { if (listener != null) listener.Stop(); } catch (Exception) { }
        lock (slk) { StopSensor(); }
    }

    public static string Status()
    {
        double sec = (DateTime.Now - rateAt).TotalSeconds;
        if (sec >= 1.5) { irRate = (int)Math.Round(irCount / sec); irCount = 0; rateAt = DateTime.Now; }
        int n; lock (lk) n = clients.Count;
        string st = sensor == null ? " | KINECT NOT RUNNING: " + Waiting() : "";
        if (reconnects > 0) st += " | Kinect picked up again " + reconnects + "x";
        if (kidHas && people > 1) st += " | the child holds the wand";
        return string.Format(CultureInfo.InvariantCulture,
            (Demo ? "DEMO | " : "") + "IR {0} fps | player {1} | people {2} | tilt {3} | games {4} | gain {5:0.00}{6}{7}{8}{9}",
            irRate, bodyNow ? "tracked" : "not seen", people, tiltNow, n, gain,
            sun > 0.02 ? (bodyNow && nearZ < 0.75 ? " | TOO CLOSE: stand 3-4 ft back" : " | VERY BRIGHT: too close, or sun / a hot lamp in view") : "", online ? "" : " | offline: using the saved game",
            st, LastError.Length > 0 ? " | last error: " + LastError : "");
    }

    // ---------- Kinect frames ----------
    static void OnFrames(object s, AllFramesReadyEventArgs e)
    {
        if (s != sensor) return;
        lastFrameAt = DateTime.Now;
        byte[] ir = null, mask = null; string body = null;
        try
        {
            using (ColorImageFrame cf = e.OpenColorImageFrame())
            {
                if (cf != null)
                {
                    if (raw == null || raw.Length != cf.PixelDataLength) raw = new byte[cf.PixelDataLength];
                    cf.CopyPixelDataTo(raw);
                    ir = ConvertIr(cf.Width, cf.Height);
                    irCount++;
                }
            }
            using (SkeletonFrame sf = e.OpenSkeletonFrame())
            {
                if (sf != null) { sf.CopySkeletonDataTo(skels); body = MakeBody(); }
            }
            using (DepthImageFrame df = e.OpenDepthImageFrame())
            {
                if (df != null)
                {
                    if (dpx == null || dpx.Length != df.PixelDataLength) dpx = new DepthImagePixel[df.PixelDataLength];
                    df.CopyDepthImagePixelDataTo(dpx);
                    mask = MakeMask(df.Width, df.Height);
                }
            }
        }
        catch (Exception ex) { LastError = ex.Message; }
        if (ir != null || body != null) Broadcast(ir, mask, body);
    }

    // 640x480 16-bit infrared (10 useful bits at the top) -> 320x240 8-bit.
    // Each output pixel is the BRIGHTEST of its 2x2 block (averaging would dim a far-away tip to a quarter), and every
    // pixel that comes out fully bright is grown by one pixel all round: the Kinect lights the room with a pattern of
    // dots, so a small reflective tip shows as a few separate bright dots; growing them joins them into one round spot.
    static byte[] ConvertIr(int w, int h)
    {
        byte[] o = new byte[5 + W * H];
        o[0] = 1; o[1] = (byte)(W & 255); o[2] = (byte)(W >> 8); o[3] = (byte)(H & 255); o[4] = (byte)(H >> 8);
        Array.Clear(hist, 0, hist.Length);
        int sat = 0;
        for (int y = 0; y < H; y++)
        {
            int r0 = (2 * y) * w, r1 = (2 * y + 1) * w;
            for (int x = 0; x < W; x++)
            {
                int a = r0 + 2 * x, b = r1 + 2 * x;
                int v = Math.Max(Math.Max(Px(a), Px(a + 1)), Math.Max(Px(b), Px(b + 1)));   // 0..1023
                hist[v]++; if (v >= 1000 && !(dpx != null && dpx.Length == W * H && dpx[y * W + x].PlayerIndex > 0)) sat++;
                pool[y * W + (Flip ? W - 1 - x : x)] = v;
            }
        }
        sun = sun * 0.9 + 0.1 * sat / (double)(W * H);
        int half0 = W * H / 2, c0 = 0, med0 = 0;
        for (int i = 0; i < 1024; i++) { c0 += hist[i]; if (c0 >= half0) { med0 = i; break; } }
        LearnTip(med0);
        double g = FixedGain > 0 ? FixedGain : gain;
        int full = Math.Min((int)Math.Ceiling(255 / g), hotLvl);   // a pixel as bright as the wand tip is always full white, whatever the gain
        for (int i = 0; i < W * H; i++) hot[i] = pool[i] >= full;
        for (int y = 0; y < H; y++)
        {
            for (int x = 0; x < W; x++)
            {
                int i = y * W + x, v = hot[i] ? 255 : (int)(pool[i] * g);
                if (v < 255)
                {
                    bool near = false;
                    for (int dy = -1; dy <= 1 && !near; dy++)
                    {
                        int yy = y + dy; if (yy < 0 || yy >= H) continue;
                        for (int dx = -1; dx <= 1; dx++) { int xx = x + dx; if (xx >= 0 && xx < W && hot[yy * W + xx]) { near = true; break; } }
                    }
                    if (near) v = 255;
                }
                else v = 255;
                o[5 + i] = (byte)v;
            }
        }
        if (FixedGain <= 0)
        {
            int half = W * H / 2, c = 0, med = 0;
            for (int i = 0; i < 1024; i++) { c += hist[i]; if (c >= half) { med = i; break; } }
            double want = 45.0 / Math.Max(4, med);
            if (want < 0.05) want = 0.05; if (want > 3) want = 3;
            gain += (want - gain) * 0.05;
        }
        return o;
    }

    // The brightest spot within wand reach of the player's hands, if it is small (a tip, not a shirt or a wall), tells how
    // bright the real tip is at this distance. Everything at least 70% as bright then counts as "tip bright": a far-away
    // or slightly dull tip still comes out full white. Until a tip has been seen, only a nearly saturated pixel counts.
    static void LearnTip(int med)
    {
        int n = hpn, near = 0, nx = 0, ny = 0;
        for (int k = 0; k < n; k++)
        {
            int x0 = Math.Max(0, hpx[k] - hpr[k]), x1 = Math.Min(W - 1, hpx[k] + hpr[k]), y0 = Math.Max(0, hpy[k] - hpr[k]), y1 = Math.Min(H - 1, hpy[k] + hpr[k]);
            for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) { int v = pool[y * W + x]; if (v > near) { near = v; nx = x; ny = y; } }
        }
        if (n > 0 && near >= Math.Max(3 * med, 200))
        {
            int cut = (int)(near * 0.7), cnt = 0;
            for (int y = Math.Max(0, ny - 12); y <= Math.Min(H - 1, ny + 12); y++)
                for (int x = Math.Max(0, nx - 12); x <= Math.Min(W - 1, nx + 12); x++) if (pool[y * W + x] >= cut) cnt++;
            if (cnt <= 80) { tipPeak = tipSeen ? tipPeak + (near - tipPeak) * 0.05 : near; tipSeen = true; }
        }
        // v45: a retroreflective tip (the Universal wand) comes back nearly saturated; when it does, only pixels close to that count as
        // tip-bright, so a close-up body or a sunny room (lots of fairly bright pixels) no longer turns white all over
        double share = tipPeak >= 900 ? 0.86 : 0.7;
        hotLvl = tipSeen ? Math.Min(980, Math.Max(Math.Max(250, (int)(3 * med)), (int)(share * tipPeak))) : 980;
    }

    static int Px(int i) { int k = 2 * i; return (raw[k] | (raw[k + 1] << 8)) >> 6; }

    // who is a person, from the depth picture: 255 = the wand player, 140 = anyone else, 0 = room. 160x120.
    static byte[] MakeMask(int w, int h)
    {
        byte[] o = new byte[5 + MW * MH];
        o[0] = 2; o[1] = (byte)(MW & 255); o[2] = (byte)(MW >> 8); o[3] = (byte)(MH & 255); o[4] = (byte)(MH >> 8);
        int sx = w / MW, sy = h / MH, wi = wandIndex + 1;
        for (int y = 0; y < MH; y++)
            for (int x = 0; x < MW; x++)
            {
                int p = dpx[(y * sy) * w + x * sx].PlayerIndex;
                o[5 + y * MW + (Flip ? MW - 1 - x : x)] = (byte)(p == 0 ? 0 : p == wi ? 255 : 140);
            }
        return o;
    }

    static readonly JointType[] joints = {
        JointType.Head, JointType.ShoulderCenter, JointType.ShoulderLeft, JointType.ShoulderRight, JointType.ElbowLeft, JointType.ElbowRight,
        JointType.WristLeft, JointType.WristRight, JointType.HandLeft, JointType.HandRight, JointType.Spine, JointType.HipCenter,
        JointType.HipLeft, JointType.HipRight, JointType.KneeLeft, JointType.KneeRight, JointType.AnkleLeft, JointType.AnkleRight };

    // how good a person is as the wand player: near the middle of the view, at a good playing distance
    static double Score(Skeleton s) { return Math.Abs(s.Position.X) + 0.5 * Math.Abs(s.Position.Z - 2.0); }

    // standing height in metres (head to the lower ankle, plus a little for the head and feet); -1 when not fully tracked
    static double Height(Skeleton s)
    {
        if (s.TrackingState != SkeletonTrackingState.Tracked) return -1;
        Joint h = s.Joints[JointType.Head], a = s.Joints[JointType.AnkleLeft], b = s.Joints[JointType.AnkleRight];
        if (h.TrackingState == JointTrackingState.NotTracked || (a.TrackingState == JointTrackingState.NotTracked && b.TrackingState == JointTrackingState.NotTracked)) return -1;
        double low = Math.Min(a.TrackingState != JointTrackingState.NotTracked ? a.Position.Y : 99, b.TrackingState != JointTrackingState.NotTracked ? b.Position.Y : 99);
        return h.Position.Y - low + 0.15;
    }

    static void Choose(List<Skeleton> seen)
    {
        DateTime now = DateTime.Now;
        Skeleton cur = null;
        foreach (Skeleton s in seen) if (s.TrackingId == lockId) cur = s;
        if (cur != null) lockSeen = now;
        if (swapReq)
        {
            swapReq = false;
            Skeleton next = null;
            foreach (Skeleton s in seen) if (s.TrackingId != lockId && (next == null || Score(s) < Score(next))) next = s;
            if (next != null) { lockId = next.TrackingId; cur = next; lockSeen = now; manualPick = true; kidHas = false; }
        }
        if (cur == null && (now - lockSeen).TotalMilliseconds > 1000)
        {
            foreach (Skeleton s in seen) if (cur == null || Score(s) < Score(cur)) cur = s;
            lockId = cur != null ? cur.TrackingId : 0;
            manualPick = false; kidVotes = 0; kidHas = false;
            if (cur != null) { lockSeen = now; StartAim(30); }
        }
        otherId = 0;
        Skeleton o2 = null;
        foreach (Skeleton s in seen) if (s.TrackingId != lockId && (o2 == null || Score(s) < Score(o2))) o2 = s;
        if (o2 != null) otherId = o2.TrackingId;
        // kid first: both fully tracked for about a second, and the other one at least 25 cm shorter
        if (KidFirst && !manualPick && cur != null && o2 != null)
        {
            double hc = Height(cur), ho = Height(o2);
            kidVotes = hc > 0 && ho > 0 && ho < hc - 0.25 ? kidVotes + 1 : 0;
            if (kidVotes > 30) { lockId = o2.TrackingId; otherId = cur.TrackingId; kidVotes = 0; manualPick = true; kidHas = true; Log("the shorter player (the child) now holds the wand"); }
        }
        if (!Lock) return;
        if (lockId != chosenA || otherId != chosenB)
        {
            try
            {
                if (lockId != 0 && otherId != 0) sensor.SkeletonStream.ChooseSkeletons(lockId, otherId);
                else if (lockId != 0) sensor.SkeletonStream.ChooseSkeletons(lockId);
                else sensor.SkeletonStream.ChooseSkeletons();
                chosenA = lockId; chosenB = otherId;
            }
            catch (Exception ex) { LastError = ex.Message; }
        }
    }

    static string MakeBody()
    {
        var seen = new List<Skeleton>();
        foreach (Skeleton sk in skels) if (sk != null && sk.TrackingState != SkeletonTrackingState.NotTracked && sk.TrackingId != 0) seen.Add(sk);
        people = seen.Count;
        if (people > 0) personAt = DateTime.Now;
        Skeleton best = null, second = null;
        if (Lock)
        {
            Choose(seen);
            for (int i = 0; i < skels.Length; i++)
            {
                Skeleton sk = skels[i];
                if (sk == null || sk.TrackingState != SkeletonTrackingState.Tracked) continue;
                if (sk.TrackingId == lockId) { best = sk; wandIndex = i; }
                else if (sk.TrackingId == otherId) second = sk;
            }
        }
        else
        {
            for (int i = 0; i < skels.Length; i++)
            {
                Skeleton sk = skels[i];
                if (sk == null || sk.TrackingState != SkeletonTrackingState.Tracked) continue;
                if (best == null || sk.Position.Z < best.Position.Z) { second = best; best = sk; wandIndex = i; }
                else second = sk;
            }
        }
        if (best == null) wandIndex = -1;
        bodyNow = best != null;
        if (best != null) Aim(best);
        // the player's hands, for learning the tip's brightness (picture pixels, mirrored like the picture)
        int hn = 0;
        if (best != null)
            foreach (JointType jt in new[] { JointType.HandLeft, JointType.HandRight })
            {
                Joint j = best.Joints[jt];
                if (j.TrackingState == JointTrackingState.NotTracked || j.Position.Z < 0.4f) continue;
                DepthImagePoint p = sensor.CoordinateMapper.MapSkeletonPointToDepthPoint(j.Position, DepthImageFormat.Resolution320x240Fps30);
                hpx[hn] = Flip ? W - 1 - p.X : p.X; hpy[hn] = p.Y; hpr[hn] = (int)Math.Max(15, 285 * 0.6 / j.Position.Z); hn++;
            }
        hpn = hn;
        long t = (long)(DateTime.UtcNow - new DateTime(1970, 1, 1)).TotalMilliseconds;
        var sb = new StringBuilder("{\"t\":" + t);
        sb.Append(",\"v\":").Append(Version);
        sb.Append(",\"lvl\":").Append(hotLvl).Append(",\"pk\":").Append(tipSeen ? (int)tipPeak : 0).Append(",\"rc\":").Append(reconnects);
        sb.Append(",\"id\":").Append(best != null ? best.TrackingId : 0).Append(",\"n\":").Append(people).Append(",\"tilt\":").Append(tiltNow);
        sb.Append(",\"sun\":").Append(sun.ToString("0.0000", CultureInfo.InvariantCulture));
        if (Demo) sb.Append(",\"demo\":1");
        sb.Append(",\"aim\":").Append(DateTime.Now < aimUntil ? 1 : 0).Append(",\"mv\":").Append(tilting ? 1 : 0);
        if (best != null)
        {
            FrameEdges c = best.ClippedEdges;
            string clip = ((c & FrameEdges.Top) != 0 ? "T" : "") + ((c & FrameEdges.Bottom) != 0 ? "B" : "") +
                          ((c & FrameEdges.Left) != 0 ? (Flip ? "R" : "L") : "") + ((c & FrameEdges.Right) != 0 ? (Flip ? "L" : "R") : "");
            sb.Append(",\"clip\":\"").Append(clip).Append('"');
            nearZ = best.Position.Z;
            sb.Append(",\"z\":").Append(best.Position.Z.ToString("0.00", CultureInfo.InvariantCulture));
        }
        sb.Append(",\"j\":"); Joints(sb, best);
        sb.Append(",\"j2\":"); Joints(sb, second);
        sb.Append('}');
        return sb.ToString();
    }

    // each joint: [x, y in the picture (0..1), distance from the Kinect (m), 2 tracked / 1 guessed / 0 not seen, X, Y in metres (Y up)]
    static void Joints(StringBuilder sb, Skeleton sk)
    {
        if (sk == null) { sb.Append("null"); return; }
        sb.Append('{');
        bool first = true;
        foreach (JointType jt in joints)
        {
            Joint j = sk.Joints[jt];
            DepthImagePoint p = sensor.CoordinateMapper.MapSkeletonPointToDepthPoint(j.Position, DepthImageFormat.Resolution320x240Fps30);
            double x = p.X / 320.0, y = p.Y / 240.0, X = j.Position.X;
            if (Flip) { x = 1 - x; X = -X; }
            int st = j.TrackingState == JointTrackingState.Tracked ? 2 : j.TrackingState == JointTrackingState.Inferred ? 1 : 0;
            if (!first) sb.Append(',');
            first = false;
            sb.Append('"').Append(jt.ToString()).Append("\":[")
              .Append(x.ToString("0.0000", CultureInfo.InvariantCulture)).Append(',')
              .Append(y.ToString("0.0000", CultureInfo.InvariantCulture)).Append(',')
              .Append(j.Position.Z.ToString("0.000", CultureInfo.InvariantCulture)).Append(',')
              .Append(st).Append(',')
              .Append(X.ToString("0.000", CultureInfo.InvariantCulture)).Append(',')
              .Append(j.Position.Y.ToString("0.000", CultureInfo.InvariantCulture)).Append(']');
        }
        sb.Append('}');
    }

    // ---------- automatic aiming: tilt the motor a few degrees at a time until the player's head and feet are both in view ----------
    static void StartAim(int sec)
    {
        if (!AutoTilt) return;
        aimUntil = DateTime.Now.AddSeconds(sec); tiltMoves = 0; tiltGood = 0;
    }

    static void Aim(Skeleton sk)
    {
        if (!AutoTilt || tilting || DateTime.Now >= aimUntil) return;
        if ((DateTime.Now - tiltAt).TotalMilliseconds < 2200) return;   // let the motor and the tracking settle between moves
        if (sk.Joints[JointType.Head].TrackingState != JointTrackingState.Tracked) return;
        var m = sensor.CoordinateMapper;
        int hy = m.MapSkeletonPointToDepthPoint(sk.Joints[JointType.Head].Position, DepthImageFormat.Resolution320x240Fps30).Y;
        int fy = 0;
        foreach (JointType jt in new[] { JointType.AnkleLeft, JointType.AnkleRight })
            if (sk.Joints[jt].TrackingState != JointTrackingState.NotTracked)
                fy = Math.Max(fy, m.MapSkeletonPointToDepthPoint(sk.Joints[jt].Position, DepthImageFormat.Resolution320x240Fps30).Y);
        FrameEdges c = sk.ClippedEdges;
        bool top = (c & FrameEdges.Top) != 0 || hy < 12, bottom = (c & FrameEdges.Bottom) != 0 || fy == 0 || fy > 234;
        int step = 0;
        if (top && !bottom) step = 4;                       // head cut off: tilt up
        else if (bottom && !top && hy > 40) step = -4;      // feet cut off and room above the head: tilt down
        else if (!top && !bottom) { if (++tiltGood > 45) aimUntil = DateTime.Now; return; }
        else return;                                        // both cut off: the player is too close, the game tells them to step back
        if (tiltMoves >= 10) { aimUntil = DateTime.Now; return; }
        tiltGood = 0; tiltMoves++;
        SetTilt(tiltNow + step);
    }

    static void SetTilt(int a)
    {
        a = Math.Max(-27, Math.Min(27, a));
        if (tilting) return;
        tilting = true; tiltAt = DateTime.Now;
        Task.Run(() =>
        {
            try { KinectSensor k = sensor; if (k != null) { k.ElevationAngle = a; tiltNow = a; } }
            catch (Exception ex) { LastError = "tilt: " + ex.Message; }
            finally { tiltAt = DateTime.Now; tilting = false; }
        });
    }

    // ---------- sending: a game that is still busy with the last frame skips this one (no backlog, no delay) ----------
    public static Action<byte[], string> Tap;   // for testing without a web browser
    static void Broadcast(byte[] ir, byte[] mask, string body)
    {
        Action<byte[], string> tap = Tap;
        if (tap != null) { if (mask != null) tap(mask, null); tap(ir, body); }
        List<Client> list; lock (lk) list = new List<Client>(clients);
        foreach (Client c in list)
        {
            if (Interlocked.CompareExchange(ref c.Busy, 1, 0) != 0) continue;
            SendTo(c, ir, mask, body);
        }
    }

    static async void SendTo(Client c, byte[] ir, byte[] mask, string body)
    {
        try
        {
            if (body != null)
            {
                byte[] b = Encoding.UTF8.GetBytes(body);
                await c.Ws.SendAsync(new ArraySegment<byte>(b), WebSocketMessageType.Text, true, CancellationToken.None);
            }
            if (mask != null) await c.Ws.SendAsync(new ArraySegment<byte>(mask), WebSocketMessageType.Binary, true, CancellationToken.None);
            if (ir != null) await c.Ws.SendAsync(new ArraySegment<byte>(ir), WebSocketMessageType.Binary, true, CancellationToken.None);
        }
        catch (Exception) { Drop(c); }
        finally { Interlocked.Exchange(ref c.Busy, 0); }
    }

    static void Drop(Client c) { lock (lk) clients.Remove(c); try { c.Ws.Abort(); } catch (Exception) { } }

    // what the game asks for: "swap" (the next person becomes the wand player), "aim" (aim the Kinect at the player again)
    public static void Command(string cmd)
    {
        if (cmd == "swap") swapReq = true;
        else if (cmd == "aim") StartAim(20);
    }

    // ---------- web server: the game page and the /kinect live feed ----------
    static async Task Serve()
    {
        while (running)
        {
            HttpListenerContext ctx;
            try { ctx = await listener.GetContextAsync(); }
            catch (Exception) { break; }
            HttpListenerContext cx = ctx;
            Forget(Task.Run(() => Handle(cx)));   // each request on its own (not awaited on purpose)
        }
    }

    static async Task Handle(HttpListenerContext ctx)
    {
        try
        {
            if (ctx.Request.Url.AbsolutePath == "/wandplay-helper")
            {
                byte[] hb = Encoding.UTF8.GetBytes("wand-play-kinect-helper " + Version);
                ctx.Response.ContentType = "text/plain"; ctx.Response.OutputStream.Write(hb, 0, hb.Length); ctx.Response.Close(); return;
            }
            if (ctx.Request.Url.AbsolutePath == "/kinect" && ctx.Request.IsWebSocketRequest)
            {
                HttpListenerWebSocketContext wsc = await ctx.AcceptWebSocketAsync(null);
                Client c = new Client { Ws = wsc.WebSocket };
                lock (lk) clients.Add(c);
                byte[] buf = new byte[1024];
                while (running && c.Ws.State == WebSocketState.Open)
                {
                    WebSocketReceiveResult r = await c.Ws.ReceiveAsync(new ArraySegment<byte>(buf), CancellationToken.None);
                    if (r.MessageType == WebSocketMessageType.Close) break;
                    if (r.MessageType == WebSocketMessageType.Text && r.Count < 64) Command(Encoding.UTF8.GetString(buf, 0, r.Count).Trim());
                }
                Drop(c);
                return;
            }
            Proxy(ctx);
        }
        catch (Exception ex) { LastError = ex.Message; try { ctx.Response.Abort(); } catch (Exception) { } }
    }

    static readonly Dictionary<string, string> types = new Dictionary<string, string> {
        { ".html", "text/html; charset=utf-8" }, { ".js", "text/javascript" }, { ".mjs", "text/javascript" }, { ".json", "application/json" },
        { ".mp3", "audio/mpeg" }, { ".png", "image/png" }, { ".svg", "image/svg+xml" }, { ".wasm", "application/wasm" },
        { ".txt", "text/plain; charset=utf-8" }, { ".zip", "application/zip" }, { ".css", "text/css" }, { ".webmanifest", "application/manifest+json" } };

    static string CachePath(string path)
    {
        if (CacheDir.Length == 0) return null;
        string p = path.EndsWith("/") ? path + "index.html" : path;
        p = p.TrimStart('/').Replace('/', Path.DirectorySeparatorChar);
        foreach (char ch in Path.GetInvalidPathChars()) if (p.IndexOf(ch) >= 0) return null;
        return Path.Combine(CacheDir, p);
    }

    // the game files: fetched fresh from the website when it answers, and kept on this PC for when it does not
    static void Proxy(HttpListenerContext ctx)
    {
        string path = ctx.Request.Url.AbsolutePath;
        if (path.Contains("..") || path.Contains("\\") || path.Contains(":")) { ctx.Response.StatusCode = 404; ctx.Response.Close(); return; }
        string cache = CachePath(path);
        byte[] body = null; int code = 0; string type = null;
        HttpWebResponse resp = null; bool fromRaw = false;
        for (int pass = 0; pass < 2 && (resp == null || (int)resp.StatusCode != 200); pass++)
        {
            if (resp != null) { resp.Close(); resp = null; }
            string rp = path.EndsWith("/") ? path + "index.html" : path;
            HttpWebRequest req = (HttpWebRequest)WebRequest.Create(pass == 0 ? Raw + rp : Site + path);
            req.AutomaticDecompression = DecompressionMethods.GZip | DecompressionMethods.Deflate;
            req.UserAgent = "wand-play-kinect-helper";
            req.Timeout = 8000;
            try { resp = (HttpWebResponse)req.GetResponse(); }
            catch (WebException we) { resp = we.Response as HttpWebResponse; }
            catch (Exception) { }
            fromRaw = pass == 0;
        }
        if (resp != null)
        {
            using (resp)
            using (Stream s = resp.GetResponseStream())
            using (MemoryStream ms = new MemoryStream())
            {
                s.CopyTo(ms); body = ms.ToArray(); code = (int)resp.StatusCode; type = resp.ContentType;
            }
            if (fromRaw && code == 200)
            {   // the repository serves every file as plain text: say what it really is
                string rx = Path.GetExtension(path.EndsWith("/") ? "index.html" : path).ToLowerInvariant();
                if (types.ContainsKey(rx)) type = types[rx];
            }
            online = code < 500;
            if (code == 200 && cache != null)
            {
                try { Directory.CreateDirectory(Path.GetDirectoryName(cache)); File.WriteAllBytes(cache, body); } catch (Exception) { }
            }
        }
        else online = false;
        if ((resp == null || code >= 500) && cache != null && File.Exists(cache))
        {
            body = File.ReadAllBytes(cache); code = 200;
            string ext = Path.GetExtension(cache).ToLowerInvariant();
            type = types.ContainsKey(ext) ? types[ext] : "application/octet-stream";
        }
        if (body == null)
        {
            code = 502; type = "text/plain; charset=utf-8";
            body = Encoding.UTF8.GetBytes("The Kinect helper could not fetch the game from the internet, and has no saved copy yet. Connect the PC to the internet once and reload.");
        }
        ctx.Response.StatusCode = code;
        if (!string.IsNullOrEmpty(type)) ctx.Response.ContentType = type;
        ctx.Response.AddHeader("Cache-Control", "no-cache");
        ctx.Response.ContentLength64 = body.Length;
        ctx.Response.OutputStream.Write(body, 0, body.Length);
        ctx.Response.Close();
    }
}
'@

$fake = @'
// ---------- DEMO ONLY: a pretend Kinect (used with -Demo, so everything but the sensor can be tried without one) ----------
// A pretend player waves a wand in front of a pretend room with one hot lamp, and jumps, raises both hands and squats in turn.
namespace Microsoft.Kinect {
public enum KinectStatus { Undefined, Disconnected, Connected, Initializing, Error, NotPowered, NotReady, DeviceNotGenuine, DeviceNotSupported, InsufficientBandwidth }
public enum ColorImageFormat { Undefined, RgbResolution640x480Fps30, InfraredResolution640x480Fps30 }
public enum DepthImageFormat { Undefined, Resolution640x480Fps30, Resolution320x240Fps30, Resolution80x60Fps30 }
public enum SkeletonTrackingState { NotTracked, PositionOnly, Tracked }
public enum JointTrackingState { NotTracked, Inferred, Tracked }
[Flags] public enum FrameEdges { None = 0, Right = 1, Left = 2, Top = 4, Bottom = 8 }
public enum JointType { HipCenter, Spine, ShoulderCenter, Head, ShoulderLeft, ElbowLeft, WristLeft, HandLeft, ShoulderRight, ElbowRight, WristRight, HandRight, HipLeft, KneeLeft, AnkleLeft, FootLeft, HipRight, KneeRight, AnkleRight, FootRight }
public struct SkeletonPoint { public float X { get; set; } public float Y { get; set; } public float Z { get; set; } }
public struct DepthImagePoint { public int X { get; set; } public int Y { get; set; } public int Depth { get; set; } }
public struct DepthImagePixel { public short PlayerIndex { get; set; } public short Depth { get; set; } }
public struct TransformSmoothParameters { public float Smoothing { get; set; } public float Correction { get; set; } public float Prediction { get; set; } public float JitterRadius { get; set; } public float MaxDeviationRadius { get; set; } }
public struct Joint { public JointType JointType { get; set; } public SkeletonPoint Position { get; set; } public JointTrackingState TrackingState { get; set; } }
public class JointCollection { internal Dictionary<JointType, Joint> d = new Dictionary<JointType, Joint>(); public Joint this[JointType t] { get { Joint j; return d.TryGetValue(t, out j) ? j : new Joint { JointType = t }; } } }
public class Skeleton { public SkeletonTrackingState TrackingState { get; set; } public int TrackingId { get; set; } public SkeletonPoint Position { get; set; } public JointCollection Joints { get; set; } public FrameEdges ClippedEdges { get; set; } }
public class ColorImageStream { public void Enable(ColorImageFormat f) { } }
public class DepthImageStream { public void Enable(DepthImageFormat f) { } }
public class SkeletonStream {
  public void Enable() { } public void Enable(TransformSmoothParameters p) { Smoothed = true; } public bool Smoothed;
  public int FrameSkeletonArrayLength { get { return 6; } } public bool AppChoosesSkeletons { get; set; }
  public int[] Chosen = new int[0]; public int ChooseCalls;
  public void ChooseSkeletons() { Chosen = new int[0]; ChooseCalls++; }
  public void ChooseSkeletons(int a) { Chosen = new[] { a }; ChooseCalls++; }
  public void ChooseSkeletons(int a, int b) { Chosen = new[] { a, b }; ChooseCalls++; } }
public class ColorImageFrame : IDisposable { internal byte[] px; public int PixelDataLength { get { return px.Length; } } public int Width { get { return 640; } } public int Height { get { return 480; } } public void CopyPixelDataTo(byte[] b) { Buffer.BlockCopy(px, 0, b, 0, px.Length); } public void Dispose() { } }
public class DepthImageFrame : IDisposable { internal DepthImagePixel[] px; public int PixelDataLength { get { return px.Length; } } public int Width { get { return 320; } } public int Height { get { return 240; } } public void CopyDepthImagePixelDataTo(DepthImagePixel[] b) { Array.Copy(px, b, px.Length); } public void Dispose() { } }
public class SkeletonFrame : IDisposable { internal Skeleton[] s; public void CopySkeletonDataTo(Skeleton[] o) { Array.Copy(s, o, s.Length); } public void Dispose() { } }
public class AllFramesReadyEventArgs : EventArgs { internal ColorImageFrame c; internal SkeletonFrame k; internal DepthImageFrame d;
  public ColorImageFrame OpenColorImageFrame() { return c; } public SkeletonFrame OpenSkeletonFrame() { return k; } public DepthImageFrame OpenDepthImageFrame() { return d; } }
public class CoordinateMapper {
  public DepthImagePoint MapSkeletonPointToDepthPoint(SkeletonPoint p, DepthImageFormat f) { float z = Math.Max(0.3f, p.Z); return new DepthImagePoint { X = (int)Math.Round(160 + p.X * 285 / z), Y = (int)Math.Round(120 - p.Y * 285 / z), Depth = (int)(p.Z * 1000) }; } }
public class StatusChangedEventArgs : EventArgs { public KinectSensor Sensor { get; internal set; } public KinectStatus Status { get; internal set; } }
public class KinectSensorCollection : System.Collections.ObjectModel.ReadOnlyCollection<KinectSensor> { public KinectSensorCollection(IList<KinectSensor> l) : base(l) { }
  public event EventHandler<StatusChangedEventArgs> StatusChanged; internal void Fire(KinectSensor k, KinectStatus st) { var h = StatusChanged; if (h != null) h(this, new StatusChangedEventArgs { Sensor = k, Status = st }); } }
public class KinectSensor {
  public static KinectSensorCollection KinectSensors = new KinectSensorCollection(new List<KinectSensor> { new KinectSensor() });
  KinectStatus st = KinectStatus.Connected; public KinectStatus Status { get { return st; } }
  public static int Starts; DateTime born = DateTime.Now; bool unplugged;
  public ColorImageStream ColorStream = new ColorImageStream(); public DepthImageStream DepthStream = new DepthImageStream(); public SkeletonStream SkeletonStream = new SkeletonStream();
  public CoordinateMapper CoordinateMapper = new CoordinateMapper();
  public static int Elev; public static int ElevSets;
  public int ElevationAngle { get { return Elev; } set { Thread.Sleep(300); Elev = value; ElevSets++; } }
  public event EventHandler<AllFramesReadyEventArgs> AllFramesReady;
  Timer tm; int n; Random rnd = new Random(7);
  public static double TruthX, TruthY;   // tip, in 320x240 picture pixels
  public static string Move = "";        // which move the fake player is doing now
  public void Start() { Starts++; if (tm != null) tm.Dispose(); tm = new Timer(Tick, null, 0, 33); }
  public void Stop() { if (tm != null) tm.Dispose(); tm = null; }
  // UNPLUG: the cable comes out at 6 s and goes back in at 10 s. FREEZE: the Kinect silently stops sending at 6 s (USB hiccup)
  void Cable() { double a = (DateTime.Now - born).TotalSeconds;
    if (E("UNPLUG") && !unplugged && a > 6) { unplugged = true; st = KinectStatus.Disconnected; Stop(); new Thread(() => KinectSensors.Fire(this, KinectStatus.Disconnected)).Start();
      new Thread(() => { Thread.Sleep(4000); st = KinectStatus.Connected; KinectSensors.Fire(this, KinectStatus.Connected); }).Start(); } }
  static double Clap, Push;
  public static bool Moves = true, Lamp = true;
  static bool E(string k) { return k == "MOVES" ? Moves : k == "LAMP" ? Lamp : false; }
  void Tick(object o) {
    Cable(); if (st != KinectStatus.Connected) return;
    if (E("FREEZE") && Starts == 1 && (DateTime.Now - born).TotalSeconds > 6) return;
    n++; double t = n / 30.0;
    bool far = E("FAR"), kid = E("KID"); double Z = far ? 3.2 : 2.0;
    double cyc = (DateTime.Now - born).TotalSeconds % 16; if (E("CLOSE") && cyc >= 4 && cyc < 8) Z = 0.8;   // CLOSE: lunges toward the TV for 4 s in every 16
    double sc = 2.0 / Z, ks = kid ? 0.62 : 1.0;   // KID: a small child (about 0.85 m tall in this pretend room), with small jumps
    // motion picks: jump lifts the whole body, arms up puts both hands over the head, squat lowers the hips
    double ph = t % 16; string mv = !E("MOVES") ? "" : ph >= 6 && ph < 6.5 ? "jump" : ph >= 10 && ph < 11.2 ? "up" : ph >= 14 && ph < 15.2 ? "squat" : "";
    Move = mv;
    double lift = mv == "jump" ? (kid ? 9 : 25) * Math.Sin((ph - 6) / 0.5 * Math.PI) : 0, drop = mv == "squat" ? 28 : 0;
    double cx = 200, top = 70 - lift + drop * 0.6;
    Func<double, double> SX0 = x => cx + (x - 200) * sc, SY0 = y => 120 + (y - 120) * sc - lift * sc;
    Func<double, double> SX = x => SX0(200 + (x - 200) * ks), SY = y => SY0(228 - (228 - y) * ks);
    // MOVES2: a clap (both hands meet in front of the chest) at 2 s and a push of the wand hand toward the TV at 4 s, every 16 s
    string m2 = !E("MOVES2") ? "" : ph >= 2 && ph < 2.6 ? "clap" : ph >= 4 && ph < 4.5 ? "push" : "";
    Clap = m2 == "clap" ? Math.Sin((ph - 2) / 0.6 * Math.PI) : 0; Push = m2 == "push" ? 0.4 * Math.Sin((ph - 4) / 0.5 * Math.PI) : 0;
    double hx = 150 + 50 * Math.Sin(t * 1.3), hy = 150 + 20 * Math.Sin(t * 2.6);   // right hand (picture pixels, 320x240, near player)
    if (mv == "up") { hx = 180; hy = 40; }
    if (Clap > 0) { hx = 200 - 38 * (1 - Clap); hy = 135; }
    double ex0 = (175 + hx) / 2 + 10, ey0 = (100 + hy) / 2 + 15, fa = Math.Atan2(hy - ey0, hx - ex0) - 0.3;
    double tx = SX(hx + 45 * Math.Cos(fa)), ty = SY(hy + 45 * Math.Sin(fa));
    TruthX = tx; TruthY = ty;
    bool hide = E("HIDE") && (t % 4) > 3;
    byte[] px = new byte[640 * 480 * 2];
    var dp = new DepthImagePixel[320 * 240];
    bool two = E("TWO"), lamp = E("LAMP");
    for (int y = 0; y < 480; y++) for (int x = 0; x < 640; x++) {
      bool dot = ((x * 7 + y * 13) % 5) == 0;                                        // projector dot pattern
      int v = dot ? 160 + rnd.Next(0, 3) * 40 : 60 + rnd.Next(0, 3) * 10;               // room (10-bit)
      double bx = x / 2.0, by = y / 2.0;
      int pl = 0;
      if (Math.Abs(bx - SX(200)) < 40 * sc * ks && by > SY(60) + drop * sc && by < SY(230)) { v = dot ? 420 + rnd.Next(0, 3) * 60 : 200; pl = 1; }   // body
      if (two && Math.Abs(bx - 70) < 28 && by > 80 && by < 225) { v = dot ? 380 : 180; pl = 2; }
      if (!hide && dot && (bx - tx) * (bx - tx) + (by - ty) * (by - ty) < (far ? 1.6 : 6)) v = E("DIM") ? 900 : 1023;   // DIM: a duller tip   // reflective tip: only the dots light up
      if (lamp && (bx - 270) * (bx - 270) + (by - 25) * (by - 25) < 10) v = 1023;                        // hot lamp: a solid bright disc
      int w = v << 6; int i = 2 * (y * 640 + x); px[i] = (byte)(w & 255); px[i + 1] = (byte)(w >> 8);
      if ((x & 1) == 0 && (y & 1) == 0) dp[(y / 2) * 320 + x / 2] = new DepthImagePixel { PlayerIndex = (short)pl, Depth = (short)(pl > 0 ? 2000 : 3500) };
    }
    var arr = new Skeleton[6];
    arr[0] = MakeSk(101, Z, SX, SY, hx, hy, top, drop, mv);
    if (two) { Func<double, double> SX2 = x => 70 + (x - 200) * 0.7, SY2 = y => 120 + (y - 120) * 0.75; arr[1] = MakeSk(202, 2.6, SX2, SY2, 238, 185, 70, 0, ""); arr[1].Position = new SkeletonPoint { X = -1.0f, Y = 0, Z = 2.6f };
      // ADULTMID: the grown-up stands in the middle and the child off to the side (the helper should still give the child the wand)
      if (E("ADULTMID")) { arr[1].Position = new SkeletonPoint { X = 0.0f, Y = 0, Z = 2.0f }; arr[0].Position = new SkeletonPoint { X = 0.7f, Y = 0, Z = (float)Z }; } }
    // the Kinect only fully tracks the people the app chose (when it chooses); the rest are position only
    var ss = SkeletonStream;
    for (int k = 0; k < 6; k++) { var s = arr[k]; if (s == null) continue;
      if (ss.AppChoosesSkeletons && Array.IndexOf(ss.Chosen, s.TrackingId) < 0) s.TrackingState = SkeletonTrackingState.PositionOnly; }
    var h = AllFramesReady; if (h != null) h(this, new AllFramesReadyEventArgs { c = new ColorImageFrame { px = px }, k = new SkeletonFrame { s = arr }, d = new DepthImageFrame { px = dp } });
  }
  static Skeleton MakeSk(int id, double Z, Func<double, double> SX, Func<double, double> SY, double hx, double hy, double top, double drop, string mv) {
    var sk = new Skeleton { TrackingState = SkeletonTrackingState.Tracked, TrackingId = id, Position = new SkeletonPoint { X = (float)((SX(200) - 160) * Z / 285), Y = 0, Z = (float)Z }, Joints = new JointCollection() };
    Action<JointType, double, double> J = (jt, x, y) => sk.Joints.d[jt] = new Joint { JointType = jt, Position = new SkeletonPoint { X = (float)((SX(x) - 160) * Z / 285), Y = (float)((120 - SY(y)) * Z / 285), Z = (float)Z }, TrackingState = JointTrackingState.Tracked };
    double d6 = drop * 0.6;
    J(JointType.Head, 200, 70 + d6); J(JointType.ShoulderCenter, 200, 98 + d6); J(JointType.ShoulderLeft, 225, 100 + d6); J(JointType.ShoulderRight, 175, 100 + d6);
    J(JointType.Spine, 200, 140 + d6); J(JointType.HipCenter, 200, 172 + drop);
    if (mv == "up") { J(JointType.ElbowLeft, 228, 70); J(JointType.WristLeft, 224, 48); J(JointType.HandLeft, 222, 40); }
    else { J(JointType.ElbowLeft, 235, 140 + d6); J(JointType.WristLeft, 238, 175 + d6); J(JointType.HandLeft, 238, 185 + d6); }
    if (id == 101 && Clap > 0) { J(JointType.WristLeft, 400 - hx + 4, hy); J(JointType.HandLeft, 400 - hx, hy); }
    double ex = (175 + hx) / 2 + 10, ey = (100 + d6 + hy) / 2 + 15; J(JointType.ElbowRight, ex, ey);
    double fx = hx - ex, fy = hy - ey, fl = Math.Sqrt(fx * fx + fy * fy); J(JointType.WristRight, hx - fx / fl * 6, hy - fy / fl * 6); J(JointType.HandRight, hx, hy);
    if (id == 101 && Push > 0) foreach (JointType pj in new[] { JointType.HandRight, JointType.WristRight }) { Joint q = sk.Joints.d[pj]; var pp = q.Position; pp.Z -= (float)Push; q.Position = pp; sk.Joints.d[pj] = q; }
    J(JointType.HipLeft, 215, 175 + drop); J(JointType.HipRight, 185, 175 + drop); J(JointType.KneeLeft, 215 + drop * 0.5, 205 + drop * 0.4); J(JointType.KneeRight, 185 - drop * 0.5, 205 + drop * 0.4);
    J(JointType.AnkleLeft, 215, 228); J(JointType.AnkleRight, 185, 228);
    return sk; }
}}
'@

Write-Host 'Starting the Wand Play Kinect helper...'
if ($Demo) {
  Write-Host 'DEMO: a pretend Kinect. Everything is tried except the sensor itself.' -ForegroundColor Yellow
  Add-Type -TypeDefinition ($src + "`n" + $fake) -IgnoreWarnings
} else {
  Add-Type -TypeDefinition $src -ReferencedAssemblies @($dll) -IgnoreWarnings
}
[WandKinect]::Demo = [bool]$Demo
[WandKinect]::Port = $Port
[WandKinect]::Lan = [bool]$Lan
[WandKinect]::Flip = [bool]$Flip
[WandKinect]::FixedGain = $Gain
[WandKinect]::Tilt = $Tilt
[WandKinect]::AutoTilt = -not $NoAutoTilt
[WandKinect]::Lock = -not $NoLock
[WandKinect]::CacheDir = Join-Path ${env:LOCALAPPDATA} 'WandPlayKinect\game'
[WandKinect]::KidFirst = -not $GrownUpWand
try { New-Item -ItemType Directory -Force -Path (Join-Path ${env:LOCALAPPDATA} 'WandPlayKinect') | Out-Null; [WandKinect]::LogPath = Join-Path ${env:LOCALAPPDATA} 'WandPlayKinect\helper.log' } catch {}
[WandKinect]::Log("helper " + [WandKinect]::Version + " starting" + $(if ($Demo) { ' (demo)' } else { '' }))
# smooth 30 pictures a second even while the PC does other things
try { (Get-Process -Id $PID).PriorityClass = 'AboveNormal' } catch {}

if ($Lan) {
  $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  if (-not $admin) { Write-Host 'For the iPad, right-click start-kinect-ipad.bat and choose "Run as administrator".' -ForegroundColor Red; exit 1 }
  try { netsh advfirewall firewall delete rule name="Wand Play Kinect" | Out-Null } catch {}
  # only devices on this home network (not the internet) may connect
  netsh advfirewall firewall add rule name="Wand Play Kinect" dir=in action=allow protocol=TCP localport=$Port remoteip=localsubnet | Out-Null
}

$err = [WandKinect]::Start()
if ($err -eq 'PORT_BUSY') {
  # already running (double-clicked twice)? then just open the game window again
  $mine = $false
  try { $mine = (Invoke-WebRequest -UseBasicParsing -TimeoutSec 3 "http://localhost:$Port/wandplay-helper").Content -like 'wand-play-kinect-helper*' } catch {}
  if ($mine) {
    Write-Host 'The Wand Play helper is already running (in its other window). Opening the game.' -ForegroundColor Yellow
    $Open = $true; $already = $true
  } else {
    Write-Host "Another program is using port $Port. Close it, or start the helper with -Port 8081 (and use that number in the address)." -ForegroundColor Red
    [WandKinect]::Log("port $Port is busy"); exit 1
  }
} elseif ($err) { Write-Host $err -ForegroundColor Red; [WandKinect]::Log($err); exit 1 }
$wait = if ($already) { '' } else { [WandKinect]::Waiting() }
if ($wait) {
  Write-Host $wait -ForegroundColor Yellow
  Write-Host 'The helper keeps running and picks the Kinect up as soon as it is ready.' -ForegroundColor Yellow
}

$url = "http://localhost:$Port/?kinect=1"
if (-not $already) {
Write-Host ''
Write-Host 'Kinect helper running.' -ForegroundColor Green
Write-Host "  On this PC: open Chrome or Edge at  $url"
if ($Lan) {
  $ips = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } | Select-Object -ExpandProperty IPAddress
  foreach ($ip in $ips) { Write-Host "  On the iPad (same Wi-Fi): open Safari at  http://${ip}:$Port/?kinect=1" }
}
Write-Host '  Keep this window open while playing. Press Ctrl+C (or close the window) to stop.'
Write-Host ''
}

if ($Open) {
  # its own browser window, full screen, sound allowed without a click (press Alt+F4 to close it)
  $prof = Join-Path ${env:LOCALAPPDATA} 'WandPlayKinect\browser'
  $exe = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "${env:ProgramFiles}\Microsoft\Edge\Application\msedge.exe",
           "${env:ProgramFiles}\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
           "${env:LOCALAPPDATA}\Google\Chrome\Application\chrome.exe") | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
  if ($exe) {
    Start-Process -FilePath $exe -ArgumentList @("--app=$url", '--start-fullscreen', "--user-data-dir=`"$prof`"",
      '--autoplay-policy=no-user-gesture-required', '--no-first-run', '--disable-features=Translate')
  } else { try { Start-Process $url } catch { Write-Host "Open $url in Chrome or Edge." } }
}

if ($already) { Start-Sleep -Seconds 2; exit 0 }
try {
  while ($true) {
    Start-Sleep -Seconds 2; [WandKinect]::Awake()
    if ([WandKinect]::LastError) { [WandKinect]::Log([WandKinect]::LastError) }
    # one status line that always fits the window (a longer line wraps and fills the window with pieces of it)
    $t = [WandKinect]::Status(); $w = 119; try { $w = [Math]::Max(40, [Console]::WindowWidth - 1) } catch { }
    if ($t.Length -gt $w) { $t = $t.Substring(0, $w) }
    Write-Host ("`r" + $t.PadRight($w)) -NoNewline
  }
} finally {
  [WandKinect]::Log('helper stopped')
  [WandKinect]::Stop()
}
