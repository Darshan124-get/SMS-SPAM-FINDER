package com.spamguard

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.spamguard/sms"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startMonitoring" -> {
                    // SMS monitoring is handled by BroadcastReceiver
                    // The receiver saves SMS to SharedPreferences
                    result.success(true)
                }
                "stopMonitoring" -> {
                    // Stop monitoring if needed
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}

