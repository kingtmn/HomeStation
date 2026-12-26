package dev.homestation.dashboard;

import android.accessibilityservice.AccessibilityService;
import android.app.ActivityOptions;
import android.content.Context;
import android.content.Intent;
import android.graphics.PixelFormat;
import android.graphics.drawable.GradientDrawable;
import android.hardware.display.DisplayManager;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.view.Display;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.view.accessibility.AccessibilityEvent;
import android.widget.TextView;

/**
 * Floating Home button hosted by an accessibility overlay so it stays visible
 * when a foreground app calls setHideOverlayWindows(true).
 */
public class BubbleA11y extends AccessibilityService {

    private static final String TAG = "hs-bubble";
    private static final int SIZE_DP = 52;

    private final Handler ui = new Handler(Looper.getMainLooper());

    private View bubble;
    private WindowManager bubbleWm;
    private int bubbleDisplay = Integer.MIN_VALUE;

    private final Runnable tick = new Runnable() {
        @Override
        public void run() {
            try { ensure(); } catch (Throwable t) { Log.w(TAG, "ensure: " + t); }
            ui.postDelayed(this, 3000);
        }
    };

    @Override
    protected void onServiceConnected() {
        Log.i(TAG, "a11y connected");
        ui.removeCallbacks(tick);
        ui.postDelayed(tick, 400);
    }

    @Override
    public void onAccessibilityEvent(AccessibilityEvent event) { /* overlay host only */ }

    @Override
    public void onInterrupt() { }

    @Override
    public void onDestroy() {
        ui.removeCallbacks(tick);
        hide();
        super.onDestroy();
    }

    private int targetDisplay() {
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
        return Display.DEFAULT_DISPLAY;
    }

    private void ensure() {
        int cur = targetDisplay();
        if (bubble != null && bubbleDisplay != cur) {
            Log.i(TAG, "display " + bubbleDisplay + " -> " + cur + ", rebuild");
            hide();
        }
        if (bubble == null) show(cur);
    }

    private int dp(Context c, float v) {
        return (int) (v * c.getResources().getDisplayMetrics().density + 0.5f);
    }

    private void show(int displayId) {
        try {
            DisplayManager dm = (DisplayManager) getSystemService(Context.DISPLAY_SERVICE);
            Display target = dm.getDisplay(displayId);
            if (target == null || !target.isValid()) {
                Log.w(TAG, "display " + displayId + " not found");
                return;
            }

            Context c = createDisplayContext(target);
            WindowManager wm = (WindowManager) c.getSystemService(Context.WINDOW_SERVICE);

            TextView v = new TextView(c);
            v.setText("⌂");
            v.setTextColor(0xFFFFFFFF);
            v.setTextSize(17);
            v.setGravity(Gravity.CENTER);
            GradientDrawable bg = new GradientDrawable();
            bg.setShape(GradientDrawable.OVAL);
            bg.setColor(0xB4101420);
            bg.setStroke(dp(c, 1), 0x55FFFFFF);
            v.setBackground(bg);
            v.setAlpha(0.80f);
            v.setOnClickListener(x -> goHome(displayId));

            WindowManager.LayoutParams lp = new WindowManager.LayoutParams(
                    dp(c, SIZE_DP), dp(c, SIZE_DP),
                    WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE
                            | WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                    PixelFormat.TRANSLUCENT);
            lp.gravity = Gravity.RIGHT | Gravity.CENTER_VERTICAL;
            lp.x = dp(c, 16);
            lp.y = 0;
            lp.setTitle("hs-bubble");

            wm.addView(v, lp);
            bubble = v;
            bubbleWm = wm;
            bubbleDisplay = displayId;
            Log.i(TAG, "bubble shown on display " + displayId);
        } catch (Throwable t) {
            Log.w(TAG, "show failed: " + t);
            bubble = null;
            bubbleWm = null;
        }
    }

    private void hide() {
        try {
            if (bubble != null && bubbleWm != null) bubbleWm.removeViewImmediate(bubble);
        } catch (Throwable ignored) {}
        bubble = null;
        bubbleWm = null;
        bubbleDisplay = Integer.MIN_VALUE;
    }

    private void goHome(int displayId) {
        Log.i(TAG, "tapped -> home on display " + displayId);
        try {
            Intent i = new Intent(this, MainActivity.class);
            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK
                    | Intent.FLAG_ACTIVITY_SINGLE_TOP
                    | Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
                    | Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED);
            ActivityOptions opts = ActivityOptions.makeBasic();
            opts.setLaunchDisplayId(displayId);
            try {
                java.lang.reflect.Method m =
                        ActivityOptions.class.getMethod("setLaunchWindowingMode", int.class);
                m.invoke(opts, 1);
            } catch (Throwable ignored) {}
            startActivity(i, opts.toBundle());
        } catch (Throwable t) {
            Log.w(TAG, "startActivity failed: " + t);
        }
    }
}
