import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/donor_repository.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';
import '../auth/screens/login_screen.dart';
import '../profile/profile_screen.dart';
import 'change_password_screen.dart';

/// Implements "Settings": notification preferences, dark mode,
/// privacy, account management, (optional) language selection.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkMode = false;
  bool _shareLocationWithHospitals = true;

  Future<void> _logout() async {
    await AuthService().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _toggleAvailability(bool value) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    await DonorRepository().setAvailability(userId, value);
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'This will submit a permanent account deletion request. '
          'Your profile will be deactivated immediately and your data '
          'purged by our team within 30 days. This cannot be undone.\n\n'
          'Continue?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    try {
      // Soft-delete: flag the profile and immediately sign the user out.
      // A real hard-delete of the auth.users row requires the Supabase
      // service_role key, which must never live in a mobile client —
      // that step runs server-side (e.g. a scheduled Edge Function).
      await SupabaseService.client
          .from('profiles')
          .update({'deletion_requested': true}).eq('id', userId);
      await AuthService().signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.settingsGrey,
      ),
      body: ListView(
        children: [
          const _SectionHeader('Account', color: AppColors.settingsGrey),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.settingsGrey,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: const Text('Edit Profile'),
            subtitle: const Text('Name, phone number'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          const _SectionHeader('Notifications', color: AppColors.notifyIndigo),
          SwitchListTile(
            activeColor: AppColors.notifyIndigo,
            title: const Text('Emergency Alerts'),
            subtitle: const Text('Get notified for nearby urgent requests'),
            value: _notificationsEnabled,
            onChanged: (v) => setState(() => _notificationsEnabled = v),
          ),
          const _SectionHeader('Appearance', color: AppColors.hospitalPurple),
          SwitchListTile(
            activeColor: AppColors.hospitalPurple,
            title: const Text('Dark Mode'),
            value: _darkMode,
            onChanged: (v) => setState(() => _darkMode = v),
          ),
          const _SectionHeader('Privacy', color: AppColors.searchTeal),
          SwitchListTile(
            activeColor: AppColors.searchTeal,
            title: const Text('Share Location with Hospitals'),
            value: _shareLocationWithHospitals,
            onChanged: (v) => setState(() => _shareLocationWithHospitals = v),
          ),
          SwitchListTile(
            activeColor: AppColors.searchTeal,
            title: const Text('Available as Donor'),
            subtitle: const Text('Toggle off if you cannot donate right now'),
            value: true,
            onChanged: _toggleAvailability,
          ),
          const _SectionHeader('Account Management', color: AppColors.settingsGrey),
          ListTile(
            leading: const Icon(Icons.lock_reset, color: AppColors.settingsGrey),
            title: const Text('Change Password'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Delete Account'),
            onTap: _confirmDeleteAccount,
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout'),
            onTap: _logout,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;
  const _SectionHeader(this.title, {this.color = Colors.red});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(title.toUpperCase(),
          style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 12, letterSpacing: 0.5)),
    );
  }
}
