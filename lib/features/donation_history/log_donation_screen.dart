import 'package:flutter/material.dart';
import '../../core/services/donor_repository.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';

/// Lets a donor log a completed donation. Feeds straight into
/// DonationHistoryScreen and updates eligibility automatically.
class LogDonationScreen extends StatefulWidget {
  const LogDonationScreen({super.key});
  @override
  State<LogDonationScreen> createState() => _LogDonationScreenState();
}

class _LogDonationScreenState extends State<LogDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationCtrl = TextEditingController();
  final _unitsCtrl = TextEditingController(text: '1');
  DateTime _date = DateTime.now();
  bool _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    setState(() => _saving = true);
    try {
      await DonorRepository().recordDonation(
        donorId: userId,
        donationDate: _date,
        location: _locationCtrl.text.trim(),
        units: int.parse(_unitsCtrl.text),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Donation logged 🩸 Thank you!')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log a Donation'),
        backgroundColor: AppColors.historyAmber,
        foregroundColor: Colors.black87,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                tileColor: AppColors.historyAmber.withOpacity(0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: const Text('Donation Date'),
                subtitle: Text(_date.toLocal().toString().split(' ').first),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                    initialDate: _date,
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(labelText: 'Donation Location / Hospital'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unitsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Units Donated'),
                validator: (v) =>
                    (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Enter a valid number' : null,
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.historyAmber, foregroundColor: Colors.black87),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black87))
                    : const Text('Save Donation'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
