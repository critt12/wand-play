# Wand Play - Kinect helper for Windows (Xbox 360 Kinect + Kinect for Windows SDK 1.8)
#
# What it does:
#   - reads the Kinect's infrared picture (the wand tip shines in the Kinect's own infrared light)
#     and its body tracking, and sends both to the game over this PC's own network connection
#   - serves the game itself at http://localhost:8080/?kinect=1 (it fetches the game from the website)
# Nothing is saved and nothing leaves the PC except the request for the game's web page.
#
# Start it with start-kinect.bat (or start-kinect-ipad.bat to play on the iPad over Wi-Fi).
# Options: -Port 8080  -Lan (allow the iPad on the same Wi-Fi; needs Run as administrator)
#          -Flip (mirror the picture left-right)  -Gain 0.3 (fixed infrared brightness instead of automatic)
#          -Tilt 10 (tilt the Kinect's motor up/down, -27 to 27 degrees, set once at start)

param([int]$Port = 8080, [switch]$Lan, [switch]$Flip, [double]$Gain = 0, [int]$Tilt = 999)

$ErrorActionPreference = 'Stop'
$dll = Join-Path ${env:ProgramFiles} 'Microsoft SDKs\Kinect\v1.8\Assemblies\Microsoft.Kinect.dll'
if (-not (Test-Path $dll)) {
  Write-Host ''
  Write-Host 'The Kinect for Windows SDK v1.8 is not installed.' -ForegroundColor Red
  Write-Host 'Install "Kinect for Windows SDK v1.8" from Microsoft (the SDK, not only the Runtime),'
  Write-Host 'restart the PC, then start this again.'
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
    public static int Port = 8080;
    public static bool Lan = false;
    public static bool Flip = false;
    public static double FixedGain = 0;
    public static int Tilt = 999;

    class Client { public WebSocket Ws; public int Busy; }

    static KinectSensor sensor;
    static HttpListener listener;
    static readonly object lk = new object();
    static readonly List<Client> clients = new List<Client>();
    static byte[] raw;
    static Skeleton[] skels;
    static double gain = 0.25;
    static readonly int[] hist = new int[1024];
    static int irCount, bodyCount, irRate;
    static bool bodyNow;
    static DateTime rateAt = DateTime.Now;
    static volatile bool running;
    public static string LastError = "";

    public static string Start()
    {
        ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
        foreach (KinectSensor k in KinectSensor.KinectSensors)
        {
            if (k.Status == KinectStatus.Connected) { sensor = k; break; }
        }
        if (sensor == null)
        {
            var sb = new StringBuilder("No working Kinect found.");
            foreach (KinectSensor k in KinectSensor.KinectSensors) sb.Append(" Kinect status: " + k.Status + ".");
            if (KinectSensor.KinectSensors.Count == 0) sb.Append(" None plugged in: check the USB cable and that the adapter's power plug is in the wall.");
            return sb.ToString();
        }
        // the infrared picture comes through the colour stream (no colour picture at the same time); body tracking needs depth
        sensor.ColorStream.Enable(ColorImageFormat.InfraredResolution640x480Fps30);
        sensor.DepthStream.Enable(DepthImageFormat.Resolution320x240Fps30);
        sensor.SkeletonStream.Enable();
        skels = new Skeleton[sensor.SkeletonStream.FrameSkeletonArrayLength];
        sensor.AllFramesReady += OnFrames;
        sensor.Start();
        if (Tilt >= -27 && Tilt <= 27) { try { sensor.ElevationAngle = Tilt; } catch (Exception) { } }

        listener = new HttpListener();
        listener.Prefixes.Add(Lan ? "http://+:" + Port + "/" : "http://localhost:" + Port + "/");
        listener.Start();
        running = true;
        Task.Run(() => Serve());
        return "";
    }

    public static void Stop()
    {
        running = false;
        try { if (listener != null) listener.Stop(); } catch (Exception) { }
        try { if (sensor != null) sensor.Stop(); } catch (Exception) { }
    }

    public static string Status()
    {
        double sec = (DateTime.Now - rateAt).TotalSeconds;
        if (sec >= 1.5)
        {
            irRate = (int)Math.Round(irCount / sec);
            irCount = 0; bodyCount = 0; rateAt = DateTime.Now;
        }
        int n; lock (lk) n = clients.Count;
        return string.Format(CultureInfo.InvariantCulture,
            "infrared {0} fps | body {1} | games connected {2} | brightness gain {3:0.00}{4}",
            irRate, bodyNow ? "tracked" : "not seen", n, gain, LastError.Length > 0 ? " | last error: " + LastError : "");
    }

    // ---------- Kinect frames ----------
    static void OnFrames(object s, AllFramesReadyEventArgs e)
    {
        byte[] ir = null; string body = null;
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
        }
        catch (Exception ex) { LastError = ex.Message; }
        if (ir != null || body != null) Broadcast(ir, body);
    }

    // 640x480 16-bit infrared (10 useful bits at the top) -> 320x240 8-bit, brightness set so the room sits low and the tip saturates
    static byte[] ConvertIr(int w, int h)
    {
        const int W = 320, H = 240;
        byte[] o = new byte[5 + W * H];
        o[0] = 1; o[1] = (byte)(W & 255); o[2] = (byte)(W >> 8); o[3] = (byte)(H & 255); o[4] = (byte)(H >> 8);
        Array.Clear(hist, 0, hist.Length);
        double g = FixedGain > 0 ? FixedGain : gain;
        for (int y = 0; y < H; y++)
        {
            int r0 = (2 * y) * w, r1 = (2 * y + 1) * w;
            for (int x = 0; x < W; x++)
            {
                int a = 2 * x;
                int v = (Px(r0 + a) + Px(r0 + a + 1) + Px(r1 + a) + Px(r1 + a + 1)) >> 2;   // 0..1023
                hist[v]++;
                int b = (int)(v * g); if (b > 255) b = 255;
                int ox = Flip ? W - 1 - x : x;
                o[5 + y * W + ox] = (byte)b;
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

    static int Px(int i) { int k = 2 * i; return (raw[k] | (raw[k + 1] << 8)) >> 6; }

    static readonly JointType[] joints = {
        JointType.Head, JointType.ShoulderLeft, JointType.ShoulderRight, JointType.ElbowLeft, JointType.ElbowRight,
        JointType.WristLeft, JointType.WristRight, JointType.HandLeft, JointType.HandRight,
        JointType.HipLeft, JointType.HipRight, JointType.KneeLeft, JointType.KneeRight, JointType.AnkleLeft, JointType.AnkleRight };

    static string MakeBody()
    {
        Skeleton best = null;
        foreach (Skeleton sk in skels)
        {
            if (sk == null || sk.TrackingState != SkeletonTrackingState.Tracked) continue;
            if (best == null || sk.Position.Z < best.Position.Z) best = sk;   // the player nearest the Kinect
        }
        bodyNow = best != null;
        long t = (long)(DateTime.UtcNow - new DateTime(1970, 1, 1)).TotalMilliseconds;
        if (best == null) return "{\"t\":" + t + ",\"j\":null}";
        bodyCount++;
        var sb = new StringBuilder("{\"t\":" + t + ",\"j\":{");
        bool first = true;
        foreach (JointType jt in joints)
        {
            Joint j = best.Joints[jt];
            DepthImagePoint p = sensor.CoordinateMapper.MapSkeletonPointToDepthPoint(j.Position, DepthImageFormat.Resolution320x240Fps30);
            double x = p.X / 320.0, y = p.Y / 240.0;
            if (Flip) x = 1 - x;
            int st = j.TrackingState == JointTrackingState.Tracked ? 2 : j.TrackingState == JointTrackingState.Inferred ? 1 : 0;
            if (!first) sb.Append(',');
            first = false;
            sb.Append('"').Append(jt.ToString()).Append("\":[")
              .Append(x.ToString("0.0000", CultureInfo.InvariantCulture)).Append(',')
              .Append(y.ToString("0.0000", CultureInfo.InvariantCulture)).Append(',')
              .Append(j.Position.Z.ToString("0.000", CultureInfo.InvariantCulture)).Append(',')
              .Append(st).Append(']');
        }
        sb.Append("}}");
        return sb.ToString();
    }

    // ---------- sending: a game that is still busy with the last frame skips this one (no backlog, no delay) ----------
    public static Action<byte[], string> Tap;   // for testing without a web browser
    static void Broadcast(byte[] ir, string body)
    {
        Action<byte[], string> tap = Tap; if (tap != null) tap(ir, body);
        List<Client> list; lock (lk) list = new List<Client>(clients);
        foreach (Client c in list)
        {
            if (Interlocked.CompareExchange(ref c.Busy, 1, 0) != 0) continue;
            SendTo(c, ir, body);
        }
    }

    static async void SendTo(Client c, byte[] ir, string body)
    {
        try
        {
            if (ir != null) await c.Ws.SendAsync(new ArraySegment<byte>(ir), WebSocketMessageType.Binary, true, CancellationToken.None);
            if (body != null)
            {
                byte[] b = Encoding.UTF8.GetBytes(body);
                await c.Ws.SendAsync(new ArraySegment<byte>(b), WebSocketMessageType.Text, true, CancellationToken.None);
            }
        }
        catch (Exception) { Drop(c); }
        finally { Interlocked.Exchange(ref c.Busy, 0); }
    }

    static void Drop(Client c) { lock (lk) clients.Remove(c); try { c.Ws.Abort(); } catch (Exception) { } }

    // ---------- web server: the game page (fetched from the website) and the /kinect live feed ----------
    static async Task Serve()
    {
        while (running)
        {
            HttpListenerContext ctx;
            try { ctx = await listener.GetContextAsync(); }
            catch (Exception) { break; }
            HttpListenerContext cx = ctx;
            Task.Run(() => Handle(cx));
        }
    }

    static async Task Handle(HttpListenerContext ctx)
    {
        try
        {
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
                }
                Drop(c);
                return;
            }
            Proxy(ctx);
        }
        catch (Exception ex) { LastError = ex.Message; try { ctx.Response.Abort(); } catch (Exception) { } }
    }

    static void Proxy(HttpListenerContext ctx)
    {
        string path = ctx.Request.Url.AbsolutePath;
        if (path.Contains("..")) { ctx.Response.StatusCode = 404; ctx.Response.Close(); return; }
        HttpWebRequest req = (HttpWebRequest)WebRequest.Create(Site + path);
        req.AutomaticDecompression = DecompressionMethods.GZip | DecompressionMethods.Deflate;
        req.UserAgent = "wand-play-kinect-helper";
        req.Timeout = 20000;
        HttpWebResponse resp = null;
        try { resp = (HttpWebResponse)req.GetResponse(); }
        catch (WebException we) { resp = we.Response as HttpWebResponse; }
        byte[] body;
        if (resp == null)
        {
            ctx.Response.StatusCode = 502; ctx.Response.ContentType = "text/plain; charset=utf-8";
            body = Encoding.UTF8.GetBytes("The Kinect helper could not fetch the game from the internet. Check the PC's internet connection and reload.");
        }
        else
        {
            using (resp)
            using (Stream s = resp.GetResponseStream())
            using (MemoryStream ms = new MemoryStream())
            {
                s.CopyTo(ms); body = ms.ToArray();
                ctx.Response.StatusCode = (int)resp.StatusCode;
                if (!string.IsNullOrEmpty(resp.ContentType)) ctx.Response.ContentType = resp.ContentType;
            }
        }
        ctx.Response.AddHeader("Cache-Control", "no-cache");
        ctx.Response.ContentLength64 = body.Length;
        ctx.Response.OutputStream.Write(body, 0, body.Length);
        ctx.Response.Close();
    }
}
'@

Write-Host 'Starting the Wand Play Kinect helper...'
Add-Type -TypeDefinition $src -ReferencedAssemblies @($dll)
[WandKinect]::Port = $Port
[WandKinect]::Lan = [bool]$Lan
[WandKinect]::Flip = [bool]$Flip
[WandKinect]::FixedGain = $Gain
[WandKinect]::Tilt = $Tilt

if ($Lan) {
  $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  if (-not $admin) { Write-Host 'For the iPad, right-click start-kinect-ipad.bat and choose "Run as administrator".' -ForegroundColor Red; exit 1 }
  try { netsh advfirewall firewall delete rule name="Wand Play Kinect" | Out-Null } catch {}
  netsh advfirewall firewall add rule name="Wand Play Kinect" dir=in action=allow protocol=TCP localport=$Port | Out-Null
}

$err = [WandKinect]::Start()
if ($err) { Write-Host $err -ForegroundColor Red; exit 1 }

Write-Host ''
Write-Host 'Kinect helper running.' -ForegroundColor Green
Write-Host "  On this PC: open Chrome or Edge at  http://localhost:$Port/?kinect=1"
if ($Lan) {
  $ips = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } | Select-Object -ExpandProperty IPAddress
  foreach ($ip in $ips) { Write-Host "  On the iPad (same Wi-Fi): open Safari at  http://${ip}:$Port/?kinect=1" }
}
Write-Host '  Keep this window open while playing. Press Ctrl+C (or close the window) to stop.'
Write-Host ''
try {
  while ($true) { Start-Sleep -Seconds 2; Write-Host ("`r" + [WandKinect]::Status() + '        ') -NoNewline }
} finally {
  [WandKinect]::Stop()
}
