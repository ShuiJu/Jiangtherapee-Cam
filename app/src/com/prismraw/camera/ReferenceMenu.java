package com.prismraw.camera;

import android.content.Context;
import android.graphics.Typeface;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.PopupWindow;
import android.widget.Switch;
import android.widget.TextView;
import java.util.WeakHashMap;

/**
 * Dropdown menu anchored to the top-bar reference-line button.
 * Combines composition grid framing (Off / Native / 3:2 / 21:9) with the independent HUD level toggle.
 */
final class ReferenceMenu {
    private static final int POPUP_BG = 0xff222427;
    private static final int POPUP_STROKE = 0xff363a40;
    private static final int ITEM_ACTIVE_BG = 0xff30363e;
    private static final int ITEM_IDLE_BG = 0xff222427;
    private static final int DIVIDER_COLOR = 0x24ffffff;
    private static final int ACCENT_TEXT = 0xffa6ceff;

    private static final WeakHashMap<Context, PopupWindow> OPEN = new WeakHashMap<>();

    static void open(MainActivity activity, MainActivity.GridViewfinder gridView, View anchor) {
        if (activity == null || gridView == null || anchor == null) return;
        PopupWindow existing = OPEN.remove(activity);
        if (existing != null && existing.isShowing()) {
            existing.dismiss();
            return;
        }

        LinearLayout panel = Ui.column(activity);
        int pad = Ui.dp(activity, 8);
        panel.setPadding(pad, pad, pad, pad);

        PopupWindow popup = new PopupWindow(panel, Ui.dp(activity, 216), -2, true);
        popup.setBackgroundDrawable(Ui.border(activity, POPUP_BG, POPUP_STROKE, 12));
        popup.setElevation(Ui.dp(activity, 10));
        popup.setOutsideTouchable(true);
        popup.setOnDismissListener(() -> {
            if (OPEN.get(activity) == popup) OPEN.remove(activity);
        });

        TextView header = Ui.overline(activity, "\u6784\u56fe\u53c2\u8003\u7ebf", Ui.DIM);
        header.setPadding(Ui.dp(activity, 12), Ui.dp(activity, 4), Ui.dp(activity, 12), Ui.dp(activity, 6));
        panel.addView(header);

        int[] modes = {
                CompositionFrame.OFF,
                CompositionFrame.NATIVE,
                CompositionFrame.RATIO_3_2,
                CompositionFrame.RATIO_21_9
        };
        String[] labels = {
                "\u5173\u95ed",
                "\u539f\u751f\u4e5d\u5bab\u683c",
                "3:2 \u4e5d\u5bab\u683c",
                "21:9 \u4e5d\u5bab\u683c"
        };
        String[] tags = {
                "grid_off",
                "grid_native",
                "grid_3_2",
                "grid_21_9"
        };

        Button[] rows = new Button[modes.length];
        for (int i = 0; i < modes.length; i++) {
            final int mode = modes[i];
            Button row = new Button(activity);
            row.setStateListAnimator(null);
            row.setElevation(0);
            row.setAllCaps(false);
            row.setTextSize(14);
            row.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
            row.setGravity(Gravity.START | Gravity.CENTER_VERTICAL);
            row.setPadding(Ui.dp(activity, 12), 0, Ui.dp(activity, 12), 0);
            row.setTag(tags[i]);
            rows[i] = row;

            row.setOnClickListener(v -> {
                CompositionGrid.setMode(activity, gridView, anchor, mode);
                gridView.mode = mode;
                gridView.shown = mode != CompositionFrame.OFF;
                refreshRows(activity, rows, modes, labels, mode);
            });

            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, Ui.dp(activity, 44));
            if (i > 0) lp.topMargin = Ui.dp(activity, 2);
            panel.addView(row, lp);
        }
        refreshRows(activity, rows, modes, labels, gridView.mode);

        // Subtle divider between composition grid and independent level toggle.
        View divider = new View(activity);
        divider.setBackgroundColor(DIVIDER_COLOR);
        LinearLayout.LayoutParams dlp = new LinearLayout.LayoutParams(-1, Ui.dp(activity, 1));
        dlp.setMargins(Ui.dp(activity, 8), Ui.dp(activity, 6), Ui.dp(activity, 8), Ui.dp(activity, 6));
        panel.addView(divider, dlp);

        Switch levelSwitch = new Switch(activity);
        levelSwitch.setText("\u53cc\u8f74\u6c34\u5e73\u4eea");
        levelSwitch.setTextColor(Ui.FOREGROUND);
        levelSwitch.setTextSize(14);
        levelSwitch.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        levelSwitch.setPadding(Ui.dp(activity, 12), 0, Ui.dp(activity, 10), 0);
        levelSwitch.setBackground(Ui.ripple(activity, ITEM_IDLE_BG, Ui.RADIUS));
        levelSwitch.setTag("hud_level_switch");
        levelSwitch.setChecked(HudLevel.isEnabled(activity));
        levelSwitch.setOnCheckedChangeListener((buttonView, checked) ->
                HudLevel.setEnabled(activity, gridView, anchor, gridView.mode, checked));
        panel.addView(levelSwitch, new LinearLayout.LayoutParams(-1, Ui.dp(activity, 48)));

        OPEN.put(activity, popup);
        int xOff = anchor.getWidth() - Ui.dp(activity, 216);
        popup.showAsDropDown(anchor, xOff, Ui.dp(activity, 6));
    }

    static void dismiss(Context context) {
        if (context == null) return;
        PopupWindow popup = OPEN.remove(context);
        if (popup != null && popup.isShowing()) {
            popup.dismiss();
        }
    }

    private static void refreshRows(Context context, Button[] rows, int[] modes, String[] labels, int activeMode) {
        for (int i = 0; i < rows.length; i++) {
            boolean active = modes[i] == activeMode;
            Button row = rows[i];
            row.setSelected(active);
            row.setText(active ? labels[i] + "   \u2713" : labels[i]);
            row.setTextColor(active ? ACCENT_TEXT : Ui.FOREGROUND);
            row.setBackground(Ui.ripple(context, active ? ITEM_ACTIVE_BG : ITEM_IDLE_BG, Ui.RADIUS));
        }
    }
}
