package com.ascension.app;

import android.os.Bundle;

import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(Bundle savedInstanceState) {
        // Ascension's own phone features: widget, pinned progress and the open-the-app reminders
        registerPlugin(AscensionNativePlugin.class);
        super.onCreate(savedInstanceState);
    }
}
