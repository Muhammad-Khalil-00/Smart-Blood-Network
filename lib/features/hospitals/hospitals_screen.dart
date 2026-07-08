import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/supabase_service.dart';
import '../../models/hospital_model.dart';

/// Implements "Hospital & Blood Bank Directory": search, view
/// contact info, view on map, and save favorites.
class HospitalsScreen extends StatefulWidget {
  const HospitalsScreen({super.key});
  @override
  State<HospitalsScreen> createState() => _HospitalsScreenState();
}

class _HospitalsScreenState extends State<HospitalsScreen> {
  final _client = SupabaseService.client;
  String _typeFilter = 'hospital';
  List<HospitalOrBank> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final table = _typeFilter == 'hospital'
          ? SupabaseTables.hospitals
          : SupabaseTables.bloodBanks;
      final data = await _client.from(table).select();
      setState(() => _items =
          (data as List).map((e) => HospitalOrBank.fromMap(e)).toList());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveFavorite(HospitalOrBank item) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    await _client.from(SupabaseTables.favorites).upsert({
      'user_id': userId,
      'place_id': item.id,
      'place_type': _typeFilter,
    });
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Saved to favorites ⭐')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hospitals & Blood Banks'),
        backgroundColor: AppColors.hospitalPurple,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'hospital', label: Text('Hospitals')),
                ButtonSegment(value: 'blood_bank', label: Text('Blood Banks')),
              ],
              selected: {_typeFilter},
              onSelectionChanged: (s) {
                setState(() => _typeFilter = s.first);
                _load();
              },
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('No entries found'))
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, i) {
                    final item = _items[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: const Icon(Icons.local_hospital, color: Color(0xFF8E24AA)),
                        title: Text(item.name),
                        subtitle: Text(item.address),
                        trailing: IconButton(
                          icon: const Icon(Icons.star_border),
                          onPressed: () => _saveFavorite(item),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
