package com.ascension.app;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.os.Build;

import org.json.JSONArray;
import org.json.JSONObject;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/**
 * Shared helpers for the phone features that live outside the app screen:
 * the pinned progress notification, the "open Ascension" reminder after a restart or unlock,
 * and the home screen widget. The app sends its latest numbers here (see AscensionNativePlugin);
 * they are kept on the phone so the widget and notifications work even when the app is closed.
 */
public class AscNative {
    static final String PREFS = "asc_native";
    static final String KEY_DATA = "data";
    static final String KEY_LAST_NUDGE = "lastNudge";
    static final String CH_PIN = "asc_progress";
    static final String CH_NUDGE = "asc_open";
    static final int ID_PIN = 9001;
    static final int ID_NUDGE = 9002;
    static final long NUDGE_GAP_MS = 3L * 60L * 60L * 1000L;   // at most one unlock reminder every 3 hours

    static SharedPreferences prefs(Context c) {
        return c.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }

    static JSONObject data(Context c) {
        try {
            return new JSONObject(prefs(c).getString(KEY_DATA, "{}"));
        } catch (Exception e) {
            return new JSONObject();
        }
    }

    static void save(Context c, String json) {
        prefs(c).edit().putString(KEY_DATA, json).apply();
    }

    static String today() {
        return new SimpleDateFormat("yyyy-MM-dd", Locale.US).format(new Date());
    }

    /** true when the saved numbers are from today (the app has been opened today) */
    static boolean fresh(JSONObject d) {
        return today().equals(d.optString("date", ""));
    }

    static PendingIntent openApp(Context c, int request) {
        Intent i = c.getPackageManager().getLaunchIntentForPackage(c.getPackageName());
        if (i == null) i = new Intent(c, MainActivity.class);
        i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP | Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED);
        int flags = PendingIntent.FLAG_UPDATE_CURRENT;
        if (Build.VERSION.SDK_INT >= 23) flags |= PendingIntent.FLAG_IMMUTABLE;
        return PendingIntent.getActivity(c, request, i, flags);
    }

    static void channels(Context c) {
        if (Build.VERSION.SDK_INT < 26) return;
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm == null) return;
        NotificationChannel pin = new NotificationChannel(CH_PIN, "Today's progress", NotificationManager.IMPORTANCE_LOW);
        pin.setDescription("A quiet notification that shows your level, today's XP and your daily minimum.");
        pin.setShowBadge(false);
        nm.createNotificationChannel(pin);
        NotificationChannel nudge = new NotificationChannel(CH_NUDGE, "Open Ascension", NotificationManager.IMPORTANCE_DEFAULT);
        nudge.setDescription("A reminder to open Ascension after you restart or unlock your phone.");
        nm.createNotificationChannel(nudge);
    }

    static boolean canNotify(Context c) {
        if (Build.VERSION.SDK_INT >= 33
                && c.checkSelfPermission("android.permission.POST_NOTIFICATIONS") != PackageManager.PERMISSION_GRANTED) {
            return false;
        }
        return true;
    }

    static Notification.Builder builder(Context c, String channel) {
        if (Build.VERSION.SDK_INT >= 26) return new Notification.Builder(c, channel);
        return new Notification.Builder(c);
    }

    static String fmt(long n) {
        return String.format(Locale.US, "%,d", n);
    }

    /** "Level 12 · F Rank · Unbreakable" */
    static String headline(JSONObject d) {
        StringBuilder s = new StringBuilder("Level ").append(d.optInt("level", 1));
        String rank = d.optString("rank", "");
        if (rank.length() > 0) s.append(" · ").append(rank);
        String title = d.optString("title", "");
        if (title.length() > 0) s.append(" · ").append(title);
        return s.toString();
    }

    /** "+280 XP today · 2/3 daily minimum · 🔥 4" */
    static String progressLine(JSONObject d) {
        if (!fresh(d)) return "New day. Open Ascension to see today's tasks.";
        StringBuilder s = new StringBuilder();
        s.append("+").append(fmt(d.optLong("today", 0))).append(" XP today");
        s.append(" · ").append(Math.min(d.optInt("minDone", 0), d.optInt("minNeed", 3))).append("/").append(d.optInt("minNeed", 3)).append(" daily minimum");
        int streak = d.optInt("streak", 0);
        if (streak > 0) s.append(" · \uD83D\uDD25 ").append(streak);
        return s.toString();
    }

    /** the pinned notification with today's progress */
    static void pinned(Context c) {
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm == null) return;
        JSONObject d = data(c);
        if (!d.optBoolean("pinned", true) || d.optInt("level", 0) == 0) {
            nm.cancel(ID_PIN);
            return;
        }
        if (!canNotify(c)) return;
        channels(c);
        StringBuilder big = new StringBuilder(progressLine(d));
        if (fresh(d)) {
            int total = d.optInt("tasksTotal", 0);
            if (total > 0) big.append("\nTasks: ").append(d.optInt("tasksDone", 0)).append(" of ").append(total).append(" done");
            JSONArray left = d.optJSONArray("tasks");
            if (left != null) {
                int shown = 0;
                for (int i = 0; i < left.length() && shown < 3; i++) {
                    JSONObject t = left.optJSONObject(i);
                    if (t != null && !t.optBoolean("d", false)) {
                        big.append("\n○ ").append(t.optString("t", ""));
                        shown++;
                    }
                }
            }
        }
        Notification.Builder b = builder(c, CH_PIN)
                .setSmallIcon(R.drawable.ic_stat_asc)
                .setContentTitle(headline(d))
                .setContentText(progressLine(d))
                .setStyle(new Notification.BigTextStyle().bigText(big.toString()))
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setShowWhen(false)
                .setContentIntent(openApp(c, 1))
                .setProgress(100, Math.max(0, Math.min(100, d.optInt("pct", 0))), false);
        if (Build.VERSION.SDK_INT < 26) b.setPriority(Notification.PRIORITY_LOW);
        try {
            nm.notify(ID_PIN, b.build());
        } catch (SecurityException e) {
            // notifications switched off for the app: nothing to do
        }
    }

    /**
     * The "open Ascension" reminder. After a restart it always shows (if switched on).
     * After an unlock it shows at most once every 3 hours, and not once everything for today is done.
     */
    static void nudge(Context c, boolean afterRestart) {
        JSONObject d = data(c);
        if (d.optInt("level", 0) == 0) return;   // the app has never been opened yet
        if (afterRestart ? !d.optBoolean("boot", true) : !d.optBoolean("unlock", true)) return;
        long now = System.currentTimeMillis();
        long last = prefs(c).getLong(KEY_LAST_NUDGE, 0);
        if (!afterRestart && now - last < NUDGE_GAP_MS) return;
        boolean allDone = fresh(d) && d.optInt("minDone", 0) >= d.optInt("minNeed", 3)
                && d.optInt("tasksDone", 0) >= d.optInt("tasksTotal", 0);
        if (!afterRestart && allDone) return;
        if (!canNotify(c)) return;
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm == null) return;
        channels(c);
        String text;
        if (!fresh(d)) text = "A new day has started. Tap to see today's tasks.";
        else if (allDone) text = "Everything for today is done. Tap to see your progress.";
        else {
            int left = Math.max(0, d.optInt("tasksTotal", 0) - d.optInt("tasksDone", 0));
            int minLeft = Math.max(0, d.optInt("minNeed", 3) - d.optInt("minDone", 0));
            text = minLeft > 0
                    ? minLeft + " more action" + (minLeft == 1 ? "" : "s") + " to reach today's minimum. Tap to open."
                    : left + " task" + (left == 1 ? "" : "s") + " left today. Tap to open.";
        }
        Notification.Builder b = builder(c, CH_NUDGE)
                .setSmallIcon(R.drawable.ic_stat_asc)
                .setContentTitle(afterRestart ? "Welcome back to Ascension" : "Ascension · " + headline(d))
                .setContentText(text)
                .setStyle(new Notification.BigTextStyle().bigText(text))
                .setAutoCancel(true)
                .setContentIntent(openApp(c, 2));
        try {
            nm.notify(ID_NUDGE, b.build());
            prefs(c).edit().putLong(KEY_LAST_NUDGE, now).apply();
        } catch (SecurityException e) {
            // notifications switched off for the app
        }
    }

    static void widgets(Context c) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        if (m == null) return;
        int[] ids = m.getAppWidgetIds(new ComponentName(c, AscWidget.class));
        if (ids == null) return;
        for (int id : ids) {
            try {
                m.updateAppWidget(id, AscWidget.views(c));
            } catch (Exception e) {
                // a widget that cannot be drawn should never stop the app
            }
        }
    }

    static void refreshAll(Context c) {
        try { pinned(c); } catch (Exception e) { }
        try { widgets(c); } catch (Exception e) { }
    }

    /** the app is on screen: the unlock reminder is not needed */
    static void opened(Context c) {
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm != null) nm.cancel(ID_NUDGE);
    }
}
