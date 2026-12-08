package com.wavora.wavora

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.TrafficStats
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.net.Inet4Address

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "wavora/device")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "wifi" -> result.success(wifi())
                        "traffic" -> result.success(traffic())
                        "askPermission" -> {
                            if (Build.VERSION.SDK_INT >= 23) {
                                requestPermissions(
                                    arrayOf(
                                        Manifest.permission.ACCESS_FINE_LOCATION,
                                        Manifest.permission.ACCESS_COARSE_LOCATION
                                    ), 1
                                )
                            }
                            result.success(null)
                        }
                        "open" -> {
                            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(call.arguments as String)))
                            result.success(null)
                        }
                        "share" -> {
                            val send = Intent(Intent.ACTION_SEND).setType("text/plain")
                                .putExtra(Intent.EXTRA_TEXT, call.arguments as String)
                            startActivity(Intent.createChooser(send, "Share result"))
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("device", e.message, null)
                }
            }
    }

    /** Details of the connected WiFi network, or null when not on WiFi. */
    @Suppress("DEPRECATION")
    private fun wifi(): Map<String, Any?>? {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val network = cm.allNetworks.firstOrNull {
            cm.getNetworkCapabilities(it)?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true
        } ?: return null
        val link = cm.getLinkProperties(network) ?: return null
        val manager = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
        val info = manager.connectionInfo
        val granted = Build.VERSION.SDK_INT < 23 ||
            checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val ssid = info.ssid?.removeSurrounding("\"")
        return mapOf(
            "ssid" to if (granted && ssid != "<unknown ssid>") ssid else null,
            "rssi" to info.rssi,
            "linkSpeed" to info.linkSpeed,
            "frequency" to info.frequency,
            "ip" to link.linkAddresses.map { it.address }.firstOrNull { it is Inet4Address }?.hostAddress,
            "gateway" to link.routes.firstOrNull { it.isDefaultRoute && it.gateway is Inet4Address }
                ?.gateway?.hostAddress,
            "security" to if (Build.VERSION.SDK_INT >= 31) info.currentSecurityType else -1
        )
    }

    /** WiFi bytes since the phone booted (total minus mobile). */
    private fun traffic(): Map<String, Long> = mapOf(
        "rx" to maxOf(0L, TrafficStats.getTotalRxBytes() - maxOf(0L, TrafficStats.getMobileRxBytes())),
        "tx" to maxOf(0L, TrafficStats.getTotalTxBytes() - maxOf(0L, TrafficStats.getMobileTxBytes()))
    )
}
