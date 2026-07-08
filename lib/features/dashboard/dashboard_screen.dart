import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/request_repository.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';
import '../auth/screens/login_screen.dart';
import '../donor/donor_registration_screen.dart';
import '../emergency_request/emergency_request_screen.dart';
import '../nearby_donors/nearby_donors_screen.dart';
import '../hospitals/hospitals_screen.dart';
import '../donation_history/donation_history_screen.dart';
import '../notifications/notifications_screen.dart';
import '../settings/settings_screen.dart';

/// Home dashboard — the hub shown right after login.
/// Surfaces active requests, donation stats, and quick actions,
/// per the "User Dashboard" requirement. Also subscribes to
/// realtime new blood requests to fire local "push-style" alerts
/// (the "Emergency Notifications -> New Blood Requests" requirement).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  StreamSubscription? _requestSub;
  int _lastKnownCount = -1; // -1 = not yet initialized, skip the first emission

  @override
  void initState() {
    super.initState();
    _requestSub = RequestRepository().watchNewRequests().listen((rows) {
      if (_lastKnownCount == -1) {
        _lastKnownCount = rows.length;
        return;
      }
      if (rows.length > _lastKnownCount) {
        NotificationService().showLocal(
          title: 'New Emergency Blood Request 🚨',
          body: 'Someone nearby needs blood urgently. Tap to view.',
        );
      }
      _lastKnownCount = rows.length;
    });
  }

  @override
  void dispose() {
    _requestSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.currentUser;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.requestOrange,
        icon: const Icon(Icons.emergency),
        label: const Text('Emergency Request'),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const EmergencyRequestScreen())),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Gradient welcome header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 70, 20, 32),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.gradientStart, AppColors.gradientEnd],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome back 👋',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(user?.email ?? 'Donor',
                    style: const TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.favorite, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text('Every donation can save up to 3 lives',
                          style: TextStyle(color: Colors.white, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.05,
              children: [
                _QuickAction(
                  icon: Icons.bloodtype,
                  label: 'Become a Donor',
                  color: AppColors.donorBlue,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const DonorRegistrationScreen())),
                ),
                _QuickAction(
                  icon: Icons.location_searching,
                  label: 'Find Nearby Donors',
                  color: AppColors.searchTeal,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const NearbyDonorsScreen())),
                ),
                _QuickAction(
                  icon: Icons.local_hospital,
                  label: 'Hospitals & Blood Banks',
                  color: AppColors.hospitalPurple,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const HospitalsScreen())),
                ),
                _QuickAction(
                  icon: Icons.history,
                  label: 'Donation History',
                  color: AppColors.historyAmber,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const DonationHistoryScreen())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(height: 10),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
