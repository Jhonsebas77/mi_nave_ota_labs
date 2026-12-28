package com.auto_log_mi_nave_ota_labs

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.os.Bundle

/**
 * Entrada del launcher: cada ícono de la app es una subclase vacía declarada
 * en el manifest, y solo una está habilitada a la vez (ver [AppIconSwitcher]).
 * Reenvía el intent a [MainActivity] y termina.
 */
abstract class LauncherActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startActivity(
            Intent(intent)
                .setClass(this, MainActivity::class.java)
                .setFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
        finish()
        disableTransition()
    }

    @Suppress("DEPRECATION")
    private fun disableTransition() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            overrideActivityTransition(OVERRIDE_TRANSITION_CLOSE, 0, 0)
        } else {
            overridePendingTransition(0, 0)
        }
    }
}

class LauncherMain : LauncherActivity()

class LauncherLight : LauncherActivity()

class LauncherOrange : LauncherActivity()
