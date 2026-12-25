package com.ayushharshit999.taskblast

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject

class DisciplineNotificationReceiver : BroadcastReceiver() {
    companion object {
        const val DISCIPLINE_CHANNEL_ID = "taskblast_discipline"
        const val TASK_CHANNEL_ID = "taskblast_tasks"
        const val EXTRA_ID = "notification_id"
        const val EXTRA_TITLE = "notification_title"
        const val EXTRA_BODY = "notification_body"
        const val EXTRA_CHANNEL = "notification_channel"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) return
        }

        AlarmScheduler.ensureChannels(context)

        val id = intent.getIntExtra(EXTRA_ID, 100)
        val channelId = intent.getStringExtra(EXTRA_CHANNEL) ?: DISCIPLINE_CHANNEL_ID
        val title = intent.getStringExtra(EXTRA_TITLE) ?: "Stay Locked In! ⚡"
        val body = intent.getStringExtra(EXTRA_BODY)
            ?: "Discipline beats motivation. Knock out 1 mission right now!"

        val launchIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentIntent = PendingIntent.getActivity(
            context,
            id,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val notification = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(contentIntent)
            .build()

        NotificationManagerCompat.from(context).notify(id, notification)
    }
}

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            AlarmScheduler.rescheduleSaved(context)
        }
    }
}

object AlarmScheduler {
    private const val PREFS_NAME = "taskblast_alarms"
    private const val KEY_DISCIPLINE = "discipline_items"
    private const val KEY_TASKS = "task_items"

    fun ensureChannels(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = context.getSystemService(NotificationManager::class.java)
            if (manager.getNotificationChannel(DisciplineNotificationReceiver.DISCIPLINE_CHANNEL_ID) == null) {
                manager.createNotificationChannel(
                    NotificationChannel(
                        DisciplineNotificationReceiver.DISCIPLINE_CHANNEL_ID,
                        "Discipline Reminders",
                        NotificationManager.IMPORTANCE_HIGH,
                    ).apply {
                        description = "Motivational reminders every 3 hours of inactivity."
                    },
                )
            }
            if (manager.getNotificationChannel(DisciplineNotificationReceiver.TASK_CHANNEL_ID) == null) {
                manager.createNotificationChannel(
                    NotificationChannel(
                        DisciplineNotificationReceiver.TASK_CHANNEL_ID,
                        "Mission Reminders",
                        NotificationManager.IMPORTANCE_HIGH,
                    ).apply {
                        description = "Scheduled reminders for individual missions."
                    },
                )
            }
        }
    }

    fun replaceGroup(
        context: Context,
        groupKey: String,
        channelId: String,
        items: List<Map<String, Any>>,
    ) {
        ensureChannels(context)
        cancelGroup(context, groupKey)

        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val array = JSONArray()
        val now = System.currentTimeMillis()

        for (item in items) {
            val id = (item["id"] as? Number)?.toInt() ?: continue
            val triggerAt = (item["triggerAtMillis"] as? Number)?.toLong() ?: continue
            if (triggerAt <= now) continue
            val title = item["title"] as? String ?: "Mission Reminder ⏰"
            val body = item["body"] as? String ?: ""

            scheduleOne(context, id, triggerAt, channelId, title, body)
            array.put(
                JSONObject().apply {
                    put("id", id)
                    put("triggerAtMillis", triggerAt)
                    put("channelId", channelId)
                    put("title", title)
                    put("body", body)
                },
            )
        }
        prefs.edit().putString(groupKey, array.toString()).apply()
    }

    fun cancelGroup(context: Context, groupKey: String) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(groupKey, null)
        if (raw != null) {
            try {
                val array = JSONArray(raw)
                val alarmManager =
                    context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                val notifManager = NotificationManagerCompat.from(context)
                for (i in 0 until array.length()) {
                    val obj = array.getJSONObject(i)
                    val id = obj.optInt("id", -1)
                    if (id != -1) {
                        cancelOne(context, alarmManager, notifManager, id)
                    }
                }
            } catch (_: Throwable) {
                // Ignore malformed cached alarms.
            }
        }
        prefs.edit().remove(groupKey).apply()
    }

    fun rescheduleSaved(context: Context) {
        ensureChannels(context)
        rescheduleKey(context, KEY_DISCIPLINE)
        rescheduleKey(context, KEY_TASKS)
    }

    private fun rescheduleKey(context: Context, groupKey: String) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(groupKey, null) ?: return
        val now = System.currentTimeMillis()
        try {
            val array = JSONArray(raw)
            for (i in 0 until array.length()) {
                val obj = array.getJSONObject(i)
                val id = obj.optInt("id", -1)
                val triggerAt = obj.optLong("triggerAtMillis", 0L)
                val channelId = obj.optString(
                    "channelId",
                    DisciplineNotificationReceiver.DISCIPLINE_CHANNEL_ID,
                )
                val title = obj.optString("title", "Stay Locked In! ⚡")
                val body = obj.optString("body", "")
                if (id != -1 && triggerAt > now) {
                    scheduleOne(context, id, triggerAt, channelId, title, body)
                }
            }
        } catch (_: Throwable) {
            // Ignore malformed cached alarms.
        }
    }

    private fun scheduleOne(
        context: Context,
        id: Int,
        triggerAt: Long,
        channelId: String,
        title: String,
        body: String,
    ) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, DisciplineNotificationReceiver::class.java).apply {
            putExtra(DisciplineNotificationReceiver.EXTRA_ID, id)
            putExtra(DisciplineNotificationReceiver.EXTRA_CHANNEL, channelId)
            putExtra(DisciplineNotificationReceiver.EXTRA_TITLE, title)
            putExtra(DisciplineNotificationReceiver.EXTRA_BODY, body)
        }
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val canExact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            alarmManager.canScheduleExactAlarms()
        if (canExact) {
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAt,
                pendingIntent,
            )
        } else {
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAt,
                pendingIntent,
            )
        }
    }

    private fun cancelOne(
        context: Context,
        alarmManager: AlarmManager,
        notifManager: NotificationManagerCompat,
        id: Int,
    ) {
        val intent = Intent(context, DisciplineNotificationReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (pendingIntent != null) {
            alarmManager.cancel(pendingIntent)
            pendingIntent.cancel()
        }
        notifManager.cancel(id)
    }

    const val GROUP_DISCIPLINE = KEY_DISCIPLINE
    const val GROUP_TASKS = KEY_TASKS
}
