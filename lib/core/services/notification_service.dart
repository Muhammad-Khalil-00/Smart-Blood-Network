import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';
import 'supabase_service.dart';

/// Combines local notifications (foreground alerts) with
/// Supabase-stored notification history (shown in the in-app
/// notifications tab). Firebase Cloud Messaging handles the
/// actual push delivery when the app is backgrounded/killed —
/// wire that up in `firebase_options.dart` once you add your
/// Firebase project.
class NotificationService {
  final _local = FlutterLocalNotificationsPlugin();
  final SupabaseClient _client = SupabaseService.client;

  Future<void> initialize() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );
  }

  Future<void> showLocal({required String title, required String body}) {
    const androidDetails = AndroidNotificationDetails(
      'emergency_channel',
      'Emergency Blood Requests',
      channelDescription: 'Alerts for urgent nearby blood requests',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    return _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  Future<List<Map<String, dynamic>>> fetchMyNotifications(
      String userId) async {
    final data = await _client
        .from(SupabaseTables.notifications)
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> markAsRead(String notificationId) async {
    await _client
        .from(SupabaseTables.notifications)
        .update({'is_read': true}).eq('id', notificationId);
  }
}
