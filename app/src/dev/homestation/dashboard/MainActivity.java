package dev.homestation.dashboard;

import android.app.Activity;
import android.app.ActivityOptions;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.drawable.Drawable;
import android.hardware.display.DisplayManager;
import android.media.MediaMetadata;
import android.media.session.MediaController;
import android.media.session.MediaSessionManager;
import android.media.session.PlaybackState;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Base64;
import android.util.Log;
import android.view.Display;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;
import android.webkit.JavascriptInterface;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.OutputStreamWriter;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;

public class MainActivity extends Activity {

    private static final String TAG = "hs-launch";
    private static final Pattern PKG = Pattern.compile("^[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+$");
    private static final int MAX_CONFIG_BYTES = 256 * 1024;

    private WebView web;
    private MediaSessionManager msm;
    private ComponentName nlComp;
    private final Handler ui = new Handler(Looper.getMainLooper());
    private Boolean rootCached;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);

        msm = (MediaSessionManager) getSystemService(Context.MEDIA_SESSION_SERVICE);
        nlComp = new ComponentName(this, NLService.class);

        web = new WebView(this);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(true);
        s.setAllowFileAccessFromFileURLs(false);
        s.setAllowUniversalAccessFromFileURLs(false);
        s.setAllowContentAccess(false);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setCacheMode(WebSettings.LOAD_DEFAULT);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
        web.setBackgroundColor(0xFF05060B);
        web.setWebChromeClient(new WebChromeClient());
        web.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                Uri uri = request.getUrl();
                return uri == null || !"file".equals(uri.getScheme())
                        || uri.getPath() == null
                        || !uri.getPath().startsWith("/android_asset/");
            }
        });
        web.addJavascriptInterface(new Bridge(), "HS");
        setContentView(web);
        hideSystemBars();
        web.loadUrl("file:///android_asset/index.html");
    }

    private void hideSystemBars() {
        try {
            getWindow().setDecorFitsSystemWindows(false);
            WindowInsetsController c = getWindow().getDecorView().getWindowInsetsController();
            if (c != null) {
                c.hide(WindowInsets.Type.statusBars() | WindowInsets.Type.navigationBars());
                c.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
            }
            getWindow().getDecorView().setOnApplyWindowInsetsListener((v, insets) -> {
                try {
                    WindowInsetsController cc = v.getWindowInsetsController();
                    if (cc != null) {
                        cc.hide(WindowInsets.Type.statusBars() | WindowInsets.Type.navigationBars());
                    }
                } catch (Exception ignored) {}
                return insets;
            });
        } catch (Exception ignored) {}
    }

    /** Use the window's current display when it still exists; otherwise fall back to the default display. */
    int myDisplayId() {
        try {
            Display current = getDisplay();
            if (current != null && displayUsable(current.getDisplayId())) {
                return current.getDisplayId();
            }
        } catch (Throwable ignored) {}
        int ext = findExternalDisplayId();
        return ext >= 0 ? ext : Display.DEFAULT_DISPLAY;
    }

    private boolean displayUsable(int id) {
        try {
            DisplayManager dm = (DisplayManager) getSystemService(Context.DISPLAY_SERVICE);
            Display d = dm.getDisplay(id);
            return d != null && d.isValid() && d.getState() != Display.STATE_OFF;
        } catch (Throwable t) {
            return false;
        }
    }

    private int findExternalDisplayId() {
        try {
            DisplayManager dm = (DisplayManager) getSystemService(Context.DISPLAY_SERVICE);
            for (Display d : dm.getDisplays()) {
                if (d.getDisplayId() != Display.DEFAULT_DISPLAY
                        && d.isValid()
                        && d.getState() != Display.STATE_OFF) {
                    return d.getDisplayId();
                }
            }
        } catch (Throwable ignored) {}
        return -1;
    }

    private boolean validPackage(String pkg) {
        return pkg != null && pkg.length() <= 256 && PKG.matcher(pkg).matches();
    }

    private boolean rootAvailable() {
        if (rootCached != null) return rootCached;
        rootCached = false;
        try {
            Process p = Runtime.getRuntime().exec(new String[]{"su", "-c", "id"});
            java.io.BufferedReader r = new java.io.BufferedReader(
                    new java.io.InputStreamReader(p.getInputStream(), StandardCharsets.UTF_8));
            String line = r.readLine();
            p.waitFor();
            rootCached = line != null && line.contains("uid=0");
        } catch (Exception ignored) {
            rootCached = false;
        }
        return rootCached;
    }

    static String su(String cmd) {
        StringBuilder sb = new StringBuilder();
        try {
            Process p = Runtime.getRuntime().exec(new String[]{"su", "-c", cmd});
            java.io.BufferedReader r = new java.io.BufferedReader(
                    new java.io.InputStreamReader(p.getInputStream(), StandardCharsets.UTF_8));
            String l;
            while ((l = r.readLine()) != null) sb.append(l).append('\n');
            p.waitFor();
        } catch (Exception e) {
            sb.append("ERR:").append(e.getMessage());
        }
        return sb.toString();
    }

    public class Bridge {

        @JavascriptInterface
        public String capabilities() {
            JSONObject o = new JSONObject();
            try {
                o.put("native", true);
                // Do not probe `su` here. Basic Mode must not request root on launch.
                o.put("root", false);
                o.put("media", hasMediaAccess());
                o.put("level", 2);
                o.put("displayId", myDisplayId());
            } catch (Exception ignored) {}
            return o.toString();
        }

        @JavascriptInterface
        public String launch(String pkg) {
            if (!validPackage(pkg)) return "ERR:invalid-package";
            try {
                Intent i = getPackageManager().getLaunchIntentForPackage(pkg);
                if (i == null) return "ERR:no-launch-intent";
                i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                int displayId = myDisplayId();

                try {
                    ActivityOptions opts = ActivityOptions.makeBasic();
                    opts.setLaunchDisplayId(displayId);
                    try {
                        java.lang.reflect.Method m =
                                ActivityOptions.class.getMethod("setLaunchWindowingMode", int.class);
                        m.invoke(opts, 1);
                    } catch (Throwable ignored) {}
                    startActivity(i, opts.toBundle());
                    Log.i(TAG, "startActivity " + pkg + " -> display " + displayId);
                    return "OK:startActivity";
                } catch (Throwable t) {
                    Log.w(TAG, "startActivity failed: " + t);
                }

                if (!rootAvailable()) return "ERR:launch-failed";
                ComponentName cn = i.getComponent();
                if (cn == null) return "ERR:no-component";
                String comp = cn.flattenToShortString();
                if (!comp.matches("^[A-Za-z0-9._]+/[A-Za-z0-9._$]+$")) return "ERR:invalid-component";
                String out = su("am start --display " + displayId
                        + " --windowingMode 1 --user 0 -n " + comp);
                if (out.contains("Error") || out.contains("Exception")) {
                    out = su("am start --windowingMode 1 --user 0 -n " + comp);
                }
                return out.trim();
            } catch (Exception e) {
                return "ERR:" + e.getMessage();
            }
        }

        @JavascriptInterface
        public void home() {
            int displayId = myDisplayId();
            try {
                Intent i = new Intent(MainActivity.this, MainActivity.class);
                i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP
                        | Intent.FLAG_ACTIVITY_REORDER_TO_FRONT);
                ActivityOptions opts = ActivityOptions.makeBasic();
                opts.setLaunchDisplayId(displayId);
                try {
                    java.lang.reflect.Method m =
                            ActivityOptions.class.getMethod("setLaunchWindowingMode", int.class);
                    m.invoke(opts, 1);
                } catch (Throwable ignored) {}
                startActivity(i, opts.toBundle());
            } catch (Throwable t) {
                if (rootAvailable()) {
                    su("am start --display " + displayId
                            + " --windowingMode 1 --user 0 -n dev.homestation.dashboard/.MainActivity");
                }
            }
        }

        @JavascriptInterface
        public String openUrl(String url) {
            try {
                if (url == null) return "ERR:empty";
                Uri uri = Uri.parse(url);
                String scheme = uri.getScheme() == null ? "" : uri.getScheme().toLowerCase(Locale.US);
                if (!"https".equals(scheme) && !"http".equals(scheme)) return "ERR:blocked-scheme";
                Intent i = new Intent(Intent.ACTION_VIEW, uri);
                i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                ActivityOptions opts = ActivityOptions.makeBasic();
                opts.setLaunchDisplayId(myDisplayId());
                startActivity(i, opts.toBundle());
                return "OK";
            } catch (Throwable t) {
                return "ERR:" + t.getMessage();
            }
        }

        @JavascriptInterface
        public String listApps() {
            JSONArray arr = new JSONArray();
            try {
                Intent main = new Intent(Intent.ACTION_MAIN, null);
                main.addCategory(Intent.CATEGORY_LAUNCHER);
                List<ResolveInfo> list = getPackageManager().queryIntentActivities(main, 0);
                PackageManager pm = getPackageManager();
                for (ResolveInfo ri : list) {
                    if (ri.activityInfo == null) continue;
                    String pkg = ri.activityInfo.packageName;
                    if (!validPackage(pkg)) continue;
                    if (getPackageName().equals(pkg)) continue;
                    JSONObject o = new JSONObject();
                    o.put("pkg", pkg);
                    o.put("name", String.valueOf(ri.loadLabel(pm)));
                    arr.put(o);
                }
            } catch (Exception e) {
                try { arr.put(new JSONObject().put("err", e.getMessage())); } catch (Exception ignored) {}
            }
            return arr.toString();
        }

        @JavascriptInterface
        public String icon(String pkg) {
            if (!validPackage(pkg)) return "";
            try {
                Drawable d = getPackageManager().getApplicationIcon(pkg);
                int w = Math.max(1, d.getIntrinsicWidth());
                int h = Math.max(1, d.getIntrinsicHeight());
                if (w > 160 || h > 160) { w = 144; h = 144; }
                Bitmap bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
                Canvas c = new Canvas(bmp);
                d.setBounds(0, 0, c.getWidth(), c.getHeight());
                d.draw(c);
                ByteArrayOutputStream bo = new ByteArrayOutputStream();
                bmp.compress(Bitmap.CompressFormat.PNG, 90, bo);
                return "data:image/png;base64," + Base64.encodeToString(bo.toByteArray(), Base64.NO_WRAP);
            } catch (Exception e) {
                return "";
            }
        }

        @JavascriptInterface
        public boolean hasMediaAccess() {
            try {
                msm.getActiveSessions(nlComp);
                return true;
            } catch (SecurityException e) {
                return false;
            }
        }

        @JavascriptInterface
        public void requestMediaAccess() {
            ui.post(() -> {
                try {
                    startActivity(new Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS")
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
                } catch (Exception ignored) {}
            });
        }

        @JavascriptInterface
        public String media() {
            JSONObject o = new JSONObject();
            try {
                MediaController mc = currentController();
                if (mc == null) {
                    o.put("ok", false);
                    o.put("reason", hasMediaAccess() ? "no-session" : "no-permission");
                    return o.toString();
                }
                o.put("ok", true);
                o.put("pkg", mc.getPackageName());
                MediaMetadata md = mc.getMetadata();
                if (md != null) {
                    o.put("title", nz(md.getString(MediaMetadata.METADATA_KEY_TITLE)));
                    o.put("artist", nz(md.getString(MediaMetadata.METADATA_KEY_ARTIST)));
                    o.put("album", nz(md.getString(MediaMetadata.METADATA_KEY_ALBUM)));
                    Bitmap art = md.getBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART);
                    if (art == null) art = md.getBitmap(MediaMetadata.METADATA_KEY_ART);
                    if (art != null) {
                        ByteArrayOutputStream bo = new ByteArrayOutputStream();
                        Bitmap sc = Bitmap.createScaledBitmap(art, 420, 420, true);
                        sc.compress(Bitmap.CompressFormat.JPEG, 86, bo);
                        o.put("art", "data:image/jpeg;base64," +
                                Base64.encodeToString(bo.toByteArray(), Base64.NO_WRAP));
                    }
                }
                PlaybackState ps = mc.getPlaybackState();
                if (ps != null) {
                    o.put("playing", ps.getState() == PlaybackState.STATE_PLAYING);
                    o.put("position", ps.getPosition());
                    o.put("canSeek", (ps.getActions() & PlaybackState.ACTION_SEEK_TO) != 0);
                    o.put("canSkip", (ps.getActions() & (PlaybackState.ACTION_SKIP_TO_NEXT
                            | PlaybackState.ACTION_SKIP_TO_PREVIOUS)) != 0);
                }
                o.put("duration", mc.getMetadata() == null ? 0 :
                        mc.getMetadata().getLong(MediaMetadata.METADATA_KEY_DURATION));
                return o.toString();
            } catch (Exception e) {
                try { o.put("ok", false); o.put("reason", String.valueOf(e.getMessage())); } catch (Exception ignored) {}
                return o.toString();
            }
        }

        @JavascriptInterface
        public void mediaAction(String act) {
            if (act == null) return;
            MediaController mc = currentController();
            if (mc == null) return;
            MediaController.TransportControls t = mc.getTransportControls();
            switch (act) {
                case "play": t.play(); break;
                case "pause": t.pause(); break;
                case "next": t.skipToNext(); break;
                case "prev": t.skipToPrevious(); break;
                case "toggle":
                    PlaybackState ps = mc.getPlaybackState();
                    if (ps != null && ps.getState() == PlaybackState.STATE_PLAYING) t.pause(); else t.play();
                    break;
                default:
                    break;
            }
        }

        @JavascriptInterface
        public void seek(long ms) {
            MediaController mc = currentController();
            if (mc != null) mc.getTransportControls().seekTo(ms);
        }

        @JavascriptInterface
        public String sleepDisplay() {
            if (!rootAvailable()) return "ERR:root-required";
            su("input keyevent 223");
            return "OK";
        }

        @JavascriptInterface
        public String getConfig() {
            try {
                File f = new File(getFilesDir(), "config.json");
                if (!f.exists()) return "{}";
                if (f.length() > MAX_CONFIG_BYTES) return "{}";
                byte[] buf = new byte[(int) f.length()];
                FileInputStream in = new FileInputStream(f);
                int n = in.read(buf);
                in.close();
                if (n <= 0) return "{}";
                return new String(buf, 0, n, StandardCharsets.UTF_8);
            } catch (Exception e) { return "{}"; }
        }

        @JavascriptInterface
        public boolean saveConfig(String json) {
            try {
                if (json == null || json.length() > MAX_CONFIG_BYTES) return false;
                new JSONObject(json);
                File tmp = new File(getFilesDir(), "config.json.tmp");
                FileOutputStream fo = new FileOutputStream(tmp);
                OutputStreamWriter w = new OutputStreamWriter(fo, StandardCharsets.UTF_8);
                w.write(json);
                w.close();
                File dest = new File(getFilesDir(), "config.json");
                if (dest.exists() && !dest.delete()) return false;
                return tmp.renameTo(dest);
            } catch (Exception e) { return false; }
        }

        @JavascriptInterface
        public int displayId() { return myDisplayId(); }

        @JavascriptInterface
        public String deviceName() {
            return android.os.Build.MODEL + " · Android " + android.os.Build.VERSION.RELEASE;
        }
    }

    private static String nz(String s) { return s == null ? "" : s; }

    private MediaController currentController() {
        try {
            List<MediaController> list = msm.getActiveSessions(nlComp);
            MediaController best = null;
            for (MediaController mc : list) {
                PlaybackState ps = mc.getPlaybackState();
                if (ps != null && ps.getState() == PlaybackState.STATE_PLAYING) return mc;
                if (best == null) best = mc;
            }
            return best;
        } catch (Exception e) {
            return null;
        }
    }

    @Override
    public void onBackPressed() {
        // Keep the dashboard from exiting on accidental back presses.
    }
}
