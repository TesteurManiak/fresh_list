package com.maniak.fresh_list

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity(), SharedTextHostApi {
    private val hostRegistrar = SharedTextHostApiRegistrar()
    private val flutterRegistrar = SharedTextFlutterApiRegistrar()
    private var pendingSharedText: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingSharedText = consumeSharedText(intent)
        hostRegistrar.register(this, flutterEngine)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        hostRegistrar.unregister(this, flutterEngine)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun getInitialSharedText(): String? {
        val text = pendingSharedText
        pendingSharedText = null
        return text
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val text = consumeSharedText(intent) ?: return
        val api = flutterEngine?.let { flutterRegistrar.getInstance(it) }
        if (api != null) {
            api.onSharedText(text)
        } else {
            pendingSharedText = text
        }
    }

    private fun consumeSharedText(intent: Intent?): String? {
        if (intent == null) return null
        if ((intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) return null
        if (intent.action != Intent.ACTION_SEND) return null
        if (intent.type?.startsWith("text/") != true) return null
        val text = intent.getStringExtra(Intent.EXTRA_TEXT) ?: return null
        intent.removeExtra(Intent.EXTRA_TEXT)
        intent.action = null
        return text
    }
}
