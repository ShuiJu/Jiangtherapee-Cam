package com.prismraw.camera;

import android.content.res.ColorStateList;
import android.view.Gravity;
import android.widget.CheckBox;
import android.widget.LinearLayout;
import android.widget.SeekBar;
import android.widget.TextView;
import org.json.JSONException;
import org.json.JSONObject;

/** The slider is always an absolute EV in hundredths, never a second offset. */
final class JtlExposure {
    private static final String AUTO = "_auto", MANUAL = "_manual", BASE = "_base", FAILED = "_failed";
    private static final String HOME = "jtl.home", TRACK = "jtl.ev", LABEL = "jtl.value";
    private static final int BLUE = 0xff2878ef;

    private static void put(JSONObject g, String name, Object value) {
        try { g.put(name, value); }
        catch (JSONException bad) { throw new IllegalArgumentException(bad); }
    }

    static void init(ColorActivity a) {
        JSONObject g = a.grade;
        // A saved explicit EV from an earlier version is a user's edit.
        if (!g.has(MANUAL)) put(g, MANUAL, g.has("ev"));
        if (!g.has(AUTO)) put(g, AUTO, true);
        g.remove(FAILED);
        if (!g.optBoolean(MANUAL)) restore(g);
    }

    private static void restore(JSONObject g) {
        put(g, MANUAL, false);
        g.remove(FAILED);
        if (!g.optBoolean(AUTO, true)) put(g, "ev", 0);
        else if (g.has(BASE)) put(g, "ev", g.optInt(BASE));
        else g.remove("ev");
    }

    static void reset(ColorActivity a, JSONObject fresh) {
        JSONObject old = a.grade;
        put(fresh, AUTO, old.optBoolean(AUTO, true));
        if (old.has(BASE)) put(fresh, BASE, old.optInt(BASE));
        restore(fresh);
    }

    static void changed(ColorActivity a, String key) {
        if (!"ev".equals(key)) return;
        put(a.grade, MANUAL, true);
        refresh(a, false);
    }

    static void bind(ColorActivity a, String key, SeekBar bar, TextView value) {
        if (!"ev".equals(key)) return;
        bar.setTag(TRACK);
        value.setTag(LABEL);
    }

    private static boolean pending(JSONObject g) {
        return g.optBoolean(AUTO,true) && !g.has(BASE) && !g.optBoolean(MANUAL) && !g.optBoolean(FAILED);
    }

    static String status(ColorActivity a, String normal) {
        return pending(a.grade) ? "正在匹配原图亮度…" : normal;
    }

    static boolean receive(ColorActivity a, JSONObject message) {
        String kind=message.optString("event");
        if ("fallback".equals(kind)) {
            // The ordinary status line is replaced by progress updates.
            TextView hint=a.exportHint;
            hint.setLayoutParams(new LinearLayout.LayoutParams(-1,-2));
            hint.setSingleLine(false);
            hint.setIncludeFontPadding(true);
            hint.setPadding(a.dp(6),a.dp(5),a.dp(6),a.dp(5));
            hint.setTextSize(14);
            hint.setTextColor(0xff903b0b);
            hint.setTextIsSelectable(true);
            hint.setAccessibilityLiveRegion(android.view.View.ACCESSIBILITY_LIVE_REGION_POLITE);
            hint.setText("硬件加速不可用，已切换到 CPU 处理");
            return true;
        }
        if ("stage".equals(kind)) {
            a.say(message.optString("text"));
            return true;
        }
        if ("error".equals(kind)) {
            boolean fatal=message.optBoolean("fatal");
            if (fatal) {
                a.opened=false;
                a.export.setEnabled(false);
                a.export.setText("请返回并重新选图");
            }
            if (pending(a.grade)) {
                put(a.grade, FAILED, true);
                refresh(a,true);
            }
            return false;
        }
        if ("source".equals(kind)) {
            // ColorActivity will enable the normal controls and start the preview.
            a.opened=true;
            refresh(a,false);
            return false;
        }
        if (!"meter".equals(kind)) return false;
        // ColorActivity checks the serial before dispatch. A late result cannot
        // overwrite a slider change, even during the debounce interval.
        JSONObject g = a.grade;
        if (!pending(g)) return true;
        int ev = message.optInt("ev", 301);
        if (message.optBoolean("failed") || ev < -300 || ev > 300) {
            put(g, FAILED, true);
            put(g, "ev", 0);
        } else {
            put(g, BASE, ev);
            restore(g);
        }
        refresh(a, true);
        return true;
    }

    static void add(ColorActivity a) {
        LinearLayout row = new LinearLayout(a);
        row.setGravity(Gravity.CENTER_VERTICAL);
        CheckBox toggle = new CheckBox(a);
        toggle.setText("自动曝光");
        toggle.setTextSize(14);
        toggle.setTextColor(0xff111827);
        toggle.setButtonTintList(ColorStateList.valueOf(BLUE));
        toggle.setChecked(a.grade.optBoolean(AUTO, true));
        toggle.setEnabled(!a.exporting && (a.opened || !a.grade.optBoolean(FAILED)));
        row.addView(toggle, new LinearLayout.LayoutParams(0, -1, 1f));
        TextView home = new TextView(a);
        home.setTag(HOME);
        home.setTextSize(13);
        home.setGravity(Gravity.CENTER);
        home.setPadding(a.dp(8), 0, a.dp(4), 0);
        row.addView(home, new LinearLayout.LayoutParams(-2, -1));
        a.panel.addView(row, new LinearLayout.LayoutParams(-1, a.dp(46)));
        toggle.setOnCheckedChangeListener((button, on) -> {
            if (a.exporting) return;
            put(a.grade, AUTO, on);
            home(a);
        });
        home.setOnClickListener(v -> home(a));
        refresh(a, false);
    }

    private static void home(ColorActivity a) {
        if (a.exporting) return;
        restore(a.grade);
        refresh(a, true);
        a.preview(false);
    }

    private static void refresh(ColorActivity a, boolean updateSlider) {
        TextView home = a.panel.findViewWithTag(HOME);
        if (home == null) return;  // Another panel is open. Bind from the recipe on return.
        JSONObject g = a.grade;
        int current = g.optInt("ev");
        boolean auto = g.optBoolean(AUTO, true);
        int base = auto ? g.optInt(BASE) : 0;
        boolean retry = auto && !g.has(BASE) && !pending(g);
        boolean active = a.opened && !a.exporting && (retry || (!pending(g) && base != current));
        String title = base == 0 ? "回到 0 EV" : "回到 " + a.number("ev", base);
        if (pending(g)) title = "正在计算…";
        else if (retry) title = !a.opened ? "未测光" : g.optBoolean(FAILED) ? "测光失败 · 重试" : "回到自动曝光";
        home.setText(title);
        home.setEnabled(active);
        home.setTextColor(active ? BLUE : 0xff737780);
        if (updateSlider) {
            SeekBar slider = a.panel.findViewWithTag(TRACK);
            TextView value = a.panel.findViewWithTag(LABEL);
            if (slider != null) slider.setProgress(current + 300);
            if (value != null) value.setText(a.number("ev", current));
        }
    }
}
