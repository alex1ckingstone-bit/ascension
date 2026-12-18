package com.ascension.app;

import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;
import android.view.View;
import android.widget.RemoteViews;

import org.json.JSONArray;
import org.json.JSONObject;

/**
 * The Ascension home screen widget: level, rank, XP bar, streak, today's XP,
 * the daily minimum and up to four of today's tasks. Tapping it opens the app.
 */
public class AscWidget extends AppWidgetProvider {

    private static final int[] TASK_ROWS = { R.id.asc_t1, R.id.asc_t2, R.id.asc_t3, R.id.asc_t4 };

    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] ids) {
        for (int id : ids) {
            try {
                manager.updateAppWidget(id, views(context));
            } catch (Exception e) {
                // never crash the home screen
            }
        }
        // keep the pinned notification honest when a new day starts
        try { AscNative.pinned(context); } catch (Exception e) { }
    }

    static RemoteViews views(Context c) {
        JSONObject d = AscNative.data(c);
        boolean fresh = AscNative.fresh(d);
        RemoteViews v = new RemoteViews(c.getPackageName(), R.layout.asc_widget);
        v.setOnClickPendingIntent(R.id.asc_root, AscNative.openApp(c, 3));

        if (d.optInt("level", 0) == 0) {
            v.setTextViewText(R.id.asc_level, "–");
            v.setTextViewText(R.id.asc_rank, "Ascension");
            v.setTextViewText(R.id.asc_xp, "Open the app to begin");
            v.setProgressBar(R.id.asc_bar, 100, 0, false);
            v.setTextViewText(R.id.asc_stats, "");
            for (int row : TASK_ROWS) v.setViewVisibility(row, View.GONE);
            v.setTextViewText(R.id.asc_foot, "Tap to open");
            return v;
        }

        v.setTextViewText(R.id.asc_level, String.valueOf(d.optInt("level", 1)));
        String rank = d.optString("rank", "");
        String title = d.optString("title", "");
        v.setTextViewText(R.id.asc_rank, title.length() > 0 ? rank + " · " + title : rank);
        String next = d.optLong("next", 0) > 0 ? " / " + AscNative.fmt(d.optLong("next", 0)) : "";
        v.setTextViewText(R.id.asc_xp, AscNative.fmt(d.optLong("xp", 0)) + next + " XP");
        v.setProgressBar(R.id.asc_bar, 100, Math.max(0, Math.min(100, d.optInt("pct", 0))), false);

        int streak = d.optInt("streak", 0);
        if (fresh) {
            int need = d.optInt("minNeed", 3);
            v.setTextViewText(R.id.asc_stats, "\uD83D\uDD25 " + streak + "   ·   +" + AscNative.fmt(d.optLong("today", 0)) + " XP today   ·   "
                    + Math.min(d.optInt("minDone", 0), need) + "/" + need + " minimum");
        } else {
            v.setTextViewText(R.id.asc_stats, "\uD83D\uDD25 " + streak + "   ·   a new day has started");
        }

        JSONArray tasks = fresh ? d.optJSONArray("tasks") : null;
        int shown = 0;
        if (tasks != null) {
            for (int i = 0; i < tasks.length() && shown < TASK_ROWS.length; i++) {
                JSONObject t = tasks.optJSONObject(i);
                if (t == null) continue;
                boolean done = t.optBoolean("d", false);
                v.setTextViewText(TASK_ROWS[shown], (done ? "✓  " : "○  ") + t.optString("t", ""));
                v.setTextColor(TASK_ROWS[shown], done ? 0xFF7FE3A8 : 0xFFE6ECFF);
                v.setViewVisibility(TASK_ROWS[shown], View.VISIBLE);
                shown++;
            }
        }
        for (int i = shown; i < TASK_ROWS.length; i++) v.setViewVisibility(TASK_ROWS[i], View.GONE);

        String foot;
        if (!fresh) foot = "Tap to start today";
        else if (d.optInt("tasksTotal", 0) == 0) foot = "No tasks today · tap to add one";
        else foot = d.optInt("tasksDone", 0) + " of " + d.optInt("tasksTotal", 0) + " tasks done · tap to open";
        v.setTextViewText(R.id.asc_foot, foot);
        return v;
    }
}
