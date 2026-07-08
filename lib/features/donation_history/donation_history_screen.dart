import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/donation_model.dart';
import 'log_donation_screen.dart';

/// Implements "Donation History": previous donations, next
/// eligibility date, total donations, and (optional) badges.
class DonationHistoryScreen extends StatefulWidget {
  const DonationHistoryScreen({super.key});
  @override
  State<DonationHistoryScreen> createState() => _DonationHistoryScreenState();
}

class _DonationHistoryScreenState extends State<DonationHistoryScreen> {
  List<Donation> _donations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    try {
      final data = await SupabaseService.client
          .from(SupabaseTables.donations)
          .select()
          .eq('donor_id', userId)
          .order('donation_date', ascending: false);
      setState(() =>
          _donations = (data as List).map((e) => Donation.fromMap(e)).toList());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _badge(int count) {
    if (count >= 20) return '🏆 Legend Donor';
    if (count >= 10) return '🥇 Gold Donor';
    if (count >= 5) return '🥈 Silver Donor';
    if (count >= 1) return '🥉 Bronze Donor';
    return 'New Donor';
  }

  @override
  Widget build(BuildContext context) {
    final nextEligible = _donations.isNotEmpty
        ? _donations.first.donationDate.add(const Duration(days: 90))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation History'),
        backgroundColor: AppColors.historyAmber,
        foregroundColor: Colors.black87,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.historyAmber,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.add),
        label: const Text('Log Donation'),
        onPressed: () async {
          final saved = await Navigator.push<bool>(context,
              MaterialPageRoute(builder: (_) => const LogDonationScreen()));
          if (saved == true) _load();
        },
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: const Color(0xFFFFB300).withOpacity(0.12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Donations: ${_donations.length}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('Achievement: ${_badge(_donations.length)}'),
                        const SizedBox(height: 4),
                        Text(nextEligible == null
                            ? 'You are eligible to donate now 🎉'
                            : 'Next eligible date: ${nextEligible.toLocal().toString().split(' ').first}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_donations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(child: Text('No donations recorded yet')),
                  )
                else
                  ..._donations.map((d) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.bloodtype, color: Color(0xFFFFB300)),
                          title: Text(d.location),
                          subtitle: Text(d.donationDate.toLocal().toString().split(' ').first),
                          trailing: Text('${d.units} unit(s)'),
                        ),
                      )),
              ],
            ),
    );
  }
}
