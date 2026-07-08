import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/supabase_service.dart';
import '../../models/notification_model.dart';

/// Implements "Emergency Notifications" list: new requests,
/// accepted requests, emergency alerts, nearby urgent cases,
/// and donation reminders.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _service = NotificationService();
  List<AppNotification> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    final raw = await _service.fetchMyNotifications(userId);
    setState(() {
      _items = raw.map((e) => AppNotification.fromMap(e)).toList();
      _loading = false;
    });
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'urgent':
        return Icons.warning_amber_rounded;
      case 'accepted':
        return Icons.check_circle_outline;
      case 'new_request':
        return Icons.bloodtype;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), backgroundColor: AppColors.notifyIndigo),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('No notifications yet'))
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, i) {
                    final n = _items[i];
                    return ListTile(
                      leading: Icon(_iconFor(n.type),
                          color: n.isRead ? Colors.grey : const Color(0xFF3949AB)),
                      title: Text(n.title,
                          style: TextStyle(
                              fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
                      subtitle: Text(n.body),
                      trailing: Text(
                        '${n.createdAt.hour}:${n.createdAt.minute.toString().padLeft(2, '0')}',
                      ),
                      onTap: () async {
                        await _service.markAsRead(n.id);
                        _load();
                      },
                    );
                  },
                ),
    );
  }
}
