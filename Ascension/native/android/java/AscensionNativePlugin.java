package com.ascension.app;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Build;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

/**
 * The bridge between the Ascension app screen (JavaScript) and the phone:
 * the app calls AscensionNative.update({...}) with its latest numbers,
 * which refreshes the widget and the pinned notification.
 * It also listens for the phone being unlocked while Ascension is still running in the background.
 */
@CapacitorPlugin(name = "AscensionNative")
public class AscensionNativePlugin extends Plugin {

    private static BroadcastReceiver unlockReceiver;

    @Override
    public void load() {
        Context app = getContext().getApplicationContext();
        if (unlockReceiver == null) {
            unlockReceiver = new BroadcastReceiver() {
                @Override
                public void onReceive(Context c, Intent i) {
                    try {
                        AscNative.widgets(c);
                        AscNative.nudge(c, false);
                    } catch (Exception e) {
                        // ignore
                    }
                }
            };
            IntentFilter f = new IntentFilter(Intent.ACTION_USER_PRESENT);
            try {
                if (Build.VERSION.SDK_INT >= 33) app.registerReceiver(unlockReceiver, f, Context.RECEIVER_EXPORTED);
                else app.registerReceiver(unlockReceiver, f);
            } catch (Exception e) {
                unlockReceiver = null;
            }
        }
    }

    @Override
    protected void handleOnResume() {
        super.handleOnResume();
        try { AscNative.opened(getContext()); } catch (Exception e) { }
    }

    @PluginMethod
    public void update(PluginCall call) {
        try {
            JSObject d = call.getData();
            AscNative.save(getContext(), d.toString());
            AscNative.refreshAll(getContext());
            call.resolve();
        } catch (Exception e) {
            call.reject("Could not update the widget: " + e.getMessage());
        }
    }

    @PluginMethod
    public void hasWidget(PluginCall call) {
        JSObject r = new JSObject();
        try {
            android.appwidget.AppWidgetManager m = android.appwidget.AppWidgetManager.getInstance(getContext());
            int[] ids = m.getAppWidgetIds(new android.content.ComponentName(getContext(), AscWidget.class));
            r.put("count", ids == null ? 0 : ids.length);
        } catch (Exception e) {
            r.put("count", 0);
        }
        call.resolve(r);
    }
}
