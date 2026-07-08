import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/location_service.dart';
import '../../core/services/request_repository.dart';
import '../../core/services/supabase_service.dart';
import '../../models/blood_request_model.dart';

/// Implements "Emergency Blood Request": blood group, units,
/// hospital details, notes, and current location sharing.
class EmergencyRequestScreen extends StatefulWidget {
  const EmergencyRequestScreen({super.key});
  @override
  State<EmergencyRequestScreen> createState() => _EmergencyRequestScreenState();
}

class _EmergencyRequestScreenState extends State<EmergencyRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _bloodGroup;
  final _unitsCtrl = TextEditingController(text: '1');
  final _hospitalNameCtrl = TextEditingController();
  final _hospitalAddressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _urgency = UrgencyLevel.high;
  double? _lat, _lng;
  bool _submitting = false;

  Future<void> _shareLocation() async {
    try {
      final pos = await LocationService().getCurrentPosition();
      setState(() { _lat = pos.latitude; _lng = pos.longitude; });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _bloodGroup == null) return;
    if (_lat == null || _lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please share your current location first')),
      );
      return;
    }
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    setState(() => _submitting = true);
    try {
      final request = BloodRequest(
        id: '',
        requesterId: userId,
        bloodGroup: _bloodGroup!,
        unitsRequired: int.parse(_unitsCtrl.text),
        hospitalName: _hospitalNameCtrl.text.trim(),
        hospitalAddress: _hospitalAddressCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        urgency: _urgency,
        status: RequestStatus.pending,
        latitude: _lat!,
        longitude: _lng!,
        createdAt: DateTime.now(),
      );
      await RequestRepository().createRequest(request);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Emergency request sent to nearby donors 🚨')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Blood Request'), backgroundColor: AppColors.requestOrange),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _bloodGroup,
                decoration: const InputDecoration(labelText: 'Required Blood Group'),
                items: BloodGroups.all
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _bloodGroup = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unitsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Units Required'),
                validator: (v) =>
                    (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Enter a valid number' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hospitalNameCtrl,
                decoration: const InputDecoration(labelText: 'Hospital Name'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hospitalAddressCtrl,
                decoration: const InputDecoration(labelText: 'Hospital Address'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Emergency Notes (optional)'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _urgency,
                decoration: const InputDecoration(labelText: 'Urgency'),
                items: const [
                  DropdownMenuItem(value: UrgencyLevel.critical, child: Text('Critical')),
                  DropdownMenuItem(value: UrgencyLevel.high, child: Text('High')),
                  DropdownMenuItem(value: UrgencyLevel.normal, child: Text('Normal')),
                ],
                onChanged: (v) => setState(() => _urgency = v!),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _shareLocation,
                icon: const Icon(Icons.share_location),
                label: Text(_lat == null ? 'Share Current Location' : 'Location Shared ✅'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.requestOrange),
                child: _submitting
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Send Emergency Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
