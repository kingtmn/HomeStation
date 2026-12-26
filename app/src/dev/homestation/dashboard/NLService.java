package dev.homestation.dashboard;

import android.service.notification.NotificationListenerService;

/**
 * Notification listener used only to grant MediaSession access.
 * It does not read or store notification content.
 */
public class NLService extends NotificationListenerService {
}
