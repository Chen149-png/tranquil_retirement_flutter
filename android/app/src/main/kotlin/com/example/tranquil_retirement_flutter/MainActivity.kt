package com.example.tranquil_retirement_flutter

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.telephony.SmsManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result
import android.content.Intent
import android.net.Uri

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.tranquil_retirement/sos"
    private val SOS_PERMISSION_REQUEST = 1001
    private var pendingSOSResult: Result? = null
    private var pendingPhone: String = ""
    private var pendingMessage: String = ""
    private var pendingAction: String = "" // "sms" or "call"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "sendSMS" -> {
                        val phone = call.argument<String>("phoneNumber") ?: ""
                        val message = call.argument<String>("message") ?: ""
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            if (ContextCompat.checkSelfPermission(
                                    this, Manifest.permission.SEND_SMS
                                ) == PackageManager.PERMISSION_GRANTED
                            ) {
                                doSendSMS(phone, message, result)
                            } else {
                                pendingSOSResult = result
                                pendingPhone = phone
                                pendingMessage = message
                                pendingAction = "sms"
                                ActivityCompat.requestPermissions(
                                    this,
                                    arrayOf(Manifest.permission.SEND_SMS),
                                    SOS_PERMISSION_REQUEST
                                )
                            }
                        } else {
                            doSendSMS(phone, message, result)
                        }
                    }
                    "makeCall" -> {
                        val phone = call.argument<String>("phoneNumber") ?: ""
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            if (ContextCompat.checkSelfPermission(
                                    this, Manifest.permission.CALL_PHONE
                                ) == PackageManager.PERMISSION_GRANTED
                            ) {
                                doMakeCall(phone, result)
                            } else {
                                pendingSOSResult = result
                                pendingPhone = phone
                                pendingAction = "call"
                                ActivityCompat.requestPermissions(
                                    this,
                                    arrayOf(Manifest.permission.CALL_PHONE),
                                    SOS_PERMISSION_REQUEST
                                )
                            }
                        } else {
                            doMakeCall(phone, result)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == SOS_PERMISSION_REQUEST) {
            val result = pendingSOSResult ?: return
            if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                when (pendingAction) {
                    "sms" -> doSendSMS(pendingPhone, pendingMessage, result)
                    "call" -> doMakeCall(pendingPhone, result)
                }
            } else {
                result.error("PERMISSION_DENIED", "权限被拒绝", null)
            }
            pendingSOSResult = null
            pendingPhone = ""
            pendingMessage = ""
            pendingAction = ""
        }
    }

    private fun doSendSMS(phone: String, message: String, result: Result) {
        try {
            val smsManager = SmsManager.getDefault()
            val parts = smsManager.divideMessage(message)
            smsManager.sendMultipartTextMessage(phone, null, parts, null, null)
            result.success(true)
        } catch (e: Exception) {
            result.error("SMS_ERROR", e.message, null)
        }
    }

    private fun doMakeCall(phone: String, result: Result) {
        try {
            val intent = Intent(Intent.ACTION_CALL).apply {
                data = Uri.parse("tel:$phone")
            }
            startActivity(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error("CALL_ERROR", e.message, null)
        }
    }
}
