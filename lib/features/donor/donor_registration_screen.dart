import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/donor_repository.dart';
import '../../core/services/location_service.dart';
import '../../core/services/supabase_service.dart';
import '../../models/donor_model.dart';

/// Implements "Donor Registration": blood group, age, gender,
/// city & location, contact, last donation date, availability,
/// medical eligibility.
class DonorRegistrationScreen extends StatefulWidget {
  const DonorRegistrationScreen({super.key});
  @override
  State<DonorRegistrationScreen> createState() => _DonorRegistrationScreenState();
}

class _DonorRegistrationScreenState extends State<DonorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _bloodGroup;
  final _ageCtrl = TextEditingController();
  String _gender = 'Male';
  final _cityCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  DateTime? _lastDonation;
  bool _available = true;
  bool _medicallyEligible = true;
  bool _saving = false;
  double? _lat, _lng;

  Future<void> _pickLocation() async {
    try {
      final pos = await LocationService().getCurrentPosition();
      setState(() { _lat = pos.latitude; _lng = pos.longitude; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location captured ✅')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _bloodGroup == null) return;
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    setState(() => _saving = true);
    try {
      final donor = Donor(
        id: userId,
        bloodGroup: _bloodGroup!,
        age: int.parse(_ageCtrl.text),
        gender: _gender,
        city: _cityCtrl.text.trim(),
        latitude: _lat,
        longitude: _lng,
        contactNumber: _contactCtrl.text.trim(),
        lastDonationDate: _lastDonation,
        isAvailable: _available,
        medicallyEligible: _medicallyEligible,
      );
      await DonorRepository().upsertDonorProfile(donor);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Donor profile saved 🎉')),
        );
        Navigator.pop(context);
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
      appBar: AppBar(title: const Text('Become a Donor'), backgroundColor: AppColors.donorBlue),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _bloodGroup,
                decoration: const InputDecoration(labelText: 'Blood Group'),
                items: BloodGroups.all
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _bloodGroup = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ageCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Age'),
                validator: (v) {
                  final age = int.tryParse(v ?? '');
                  if (age == null) return 'Enter a valid age';
                  if (age < AppConstants.minDonorAge || age > AppConstants.maxDonorAge) {
                    return 'Donor age must be ${AppConstants.minDonorAge}-${AppConstants.maxDonorAge}';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: ['Male', 'Female', 'Other']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _gender = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cityCtrl,
                decoration: const InputDecoration(labelText: 'City'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contactCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Contact Number'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickLocation,
                icon: const Icon(Icons.my_location),
                label: Text(_lat == null ? 'Capture Current Location' : 'Location Captured ✅'),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Last Donation Date'),
                subtitle: Text(_lastDonation == null
                    ? 'Not set (first-time donor)'
                    : _lastDonation!.toLocal().toString().split(' ').first),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                    initialDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _lastDonation = picked);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available for Donation'),
                value: _available,
                onChanged: (v) => setState(() => _available = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Medically Eligible'),
                subtitle: const Text('No chronic illness, not on blood thinners, etc.'),
                value: _medicallyEligible,
                onChanged: (v) => setState(() => _medicallyEligible = v),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save Donor Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
