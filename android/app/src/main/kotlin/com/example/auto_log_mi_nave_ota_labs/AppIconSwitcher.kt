package com.auto_log_mi_nave_ota_labs

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Cambia el ícono de la app habilitando una de las [LauncherActivity] y
 * deshabilitando las demás. El id `null` es el ícono principal.
 */
class AppIconSwitcher(private val context: Context) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "isSupported" -> result.success(true)
                "currentIcon" -> result.success(currentIcon())
                "setIcon" -> {
                    val id = call.argument<String>("id")
                    if (id !in LAUNCHERS) {
                        result.error("unknown_icon", "El ícono '$id' no existe en esta versión", null)
                        return
                    }
                    setIcon(id)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: RuntimeException) {
            result.error("failed", e.message, null)
        }
    }

    // Sin cambios previos todos están en estado DEFAULT: aplica el manifest,
    // que solo habilita el principal.
    private fun currentIcon(): String? =
        LAUNCHERS.entries.firstOrNull { (_, launcher) ->
            context.packageManager.getComponentEnabledSetting(component(launcher)) ==
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        }?.key

    private fun setIcon(id: String?) {
        if (id == currentIcon()) return
        // Primero se habilita el nuevo, para que la app nunca se quede sin
        // ninguna entrada en el launcher.
        setState(LAUNCHERS.getValue(id), PackageManager.COMPONENT_ENABLED_STATE_ENABLED)
        LAUNCHERS.filterKeys { it != id }.values.forEach {
            setState(it, PackageManager.COMPONENT_ENABLED_STATE_DISABLED)
        }
    }

    private fun setState(launcher: Class<out LauncherActivity>, state: Int) =
        context.packageManager.setComponentEnabledSetting(
            component(launcher),
            state,
            PackageManager.DONT_KILL_APP,
        )

    private fun component(launcher: Class<out LauncherActivity>) = ComponentName(context, launcher)

    companion object {
        const val CHANNEL = "auto_log/app_icon"

        private val LAUNCHERS: Map<String?, Class<out LauncherActivity>> =
            mapOf(
                null to LauncherMain::class.java,
                "light" to LauncherLight::class.java,
                "orange" to LauncherOrange::class.java,
            )
    }
}
