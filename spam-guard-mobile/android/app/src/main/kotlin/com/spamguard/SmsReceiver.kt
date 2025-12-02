package com.spamguard

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.provider.Telephony
import android.telephony.SmsMessage
import android.content.SharedPreferences

class SmsReceiver : BroadcastReceiver() {
    private val PREFS_NAME = "spam_guard_prefs"
    private val PENDING_SMS_KEY = "pending_sms"
    
    override fun onReceive(context: Context, intent: Intent) {
        if (Telephony.Sms.Intents.SMS_RECEIVED_ACTION == intent.action) {
            val bundle: Bundle? = intent.extras
            if (bundle != null) {
                val pdus = bundle.get("pdus") as? Array<*>
                if (pdus != null) {
                    val messages = arrayOfNulls<SmsMessage>(pdus.size)
                    for (i in pdus.indices) {
                        val pdu = pdus[i] as ByteArray
                        val format = bundle.getString("format")
                        messages[i] = SmsMessage.createFromPdu(pdu, format)
                    }
                    
                    // Extract SMS content
                    val smsBody = StringBuilder()
                    var sender: String? = null
                    
                    for (message in messages) {
                        if (message != null) {
                            smsBody.append(message.messageBody)
                            if (sender == null) {
                                sender = message.originatingAddress
                            }
                        }
                    }
                    
                    val messageText = smsBody.toString()
                    
                    // Store SMS in SharedPreferences for Flutter to pick up
                    savePendingSms(context, sender ?: "Unknown", messageText)
                }
            }
        }
    }
    
    private fun savePendingSms(context: Context, sender: String, message: String) {
        val prefs: SharedPreferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val editor = prefs.edit()
        
        // Store as JSON-like string (simple format)
        val smsData = "$sender|$message|${System.currentTimeMillis()}"
        val existing = prefs.getString(PENDING_SMS_KEY, "")
        val updated = if (existing.isNullOrEmpty()) {
            smsData
        } else {
            "$existing\n$smsData"
        }
        
        editor.putString(PENDING_SMS_KEY, updated)
        editor.apply()
    }
}

