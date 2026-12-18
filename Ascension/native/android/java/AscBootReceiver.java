package com.ascension.app;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/**
 * Runs after the phone restarts (and after Ascension is updated):
 * puts the pinned progress notification back, refreshes the widget,
 * and after a restart shows the "Welcome back" reminder to open the app.
 */
public class AscBootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        String a = intent == null ? "" : String.valueOf(intent.getAction());
        try {
            AscNative.refreshAll(context);
            if (Intent.ACTION_BOOT_COMPLETED.equals(a) || "android.intent.action.QUICKBOOT_POWERON".equals(a)) {
                AscNative.nudge(context, true);
            }
        } catch (Exception e) {
            // never crash on start-up
        }
    }
}
