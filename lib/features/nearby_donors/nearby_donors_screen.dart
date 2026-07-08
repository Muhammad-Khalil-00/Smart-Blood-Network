import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/donor_repository.dart';
import '../../core/services/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/donor_model.dart';

/// Implements "Nearby Donor Search": filter by blood group,
/// filter by distance, view availability, contact donors — plus
/// a live map view showing your position and every matching donor.
///
/// Uses OpenStreetMap via `flutter_map` (no API key needed), unlike
/// Google Maps which requires billing + an API key to be configured
/// in the Google Cloud Console before it will render anything.
class NearbyDonorsScreen extends StatefulWidget {
  const NearbyDonorsScreen({super.key});
  @override
  State<NearbyDonorsScreen> createState() => _NearbyDonorsScreenState();
}

class _NearbyDonorsScreenState extends State<NearbyDonorsScreen> {
  String? _bloodGroup;
  double _radiusKm = AppConstants.defaultSearchRadiusKm;
  bool _loading = true;
  List<_DonorWithDistance> _results = [];
  double? _myLat, _myLng;
  String? _locationWarning;
  bool _showMap = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _locationWarning = null; });

    // Try to get GPS position. If it fails (very common on emulators
    // that don't have a location fix set), we DON'T give up — we just
    // skip distance filtering and show every matching donor instead of
    // leaving the screen blank.
    try {
      final pos = await LocationService().getCurrentPosition();
      _myLat = pos.latitude;
      _myLng = pos.longitude;
    } catch (e) {
      _myLat = null;
      _myLng = null;
      _locationWarning =
      'Could not get your GPS location ($e). Showing all matching donors without distance filtering.\n'
          'On an emulator: open the ⋮ (extended controls) → Location tab and set a location, then retry.';
    }

    try {
      final donors = await DonorRepository()
          .searchDonors(bloodGroup: _bloodGroup, onlyAvailable: true);

      List<_DonorWithDistance> withDistance;
      if (_myLat != null && _myLng != null) {
        withDistance = donors
            .where((d) => d.latitude != null && d.longitude != null)
            .map((d) => _DonorWithDistance(
          d,
          LocationService().distanceInKm(
            _myLat!, _myLng!, d.latitude!, d.longitude!,
          ),
        ))
            .where((d) => d.distanceKm <= _radiusKm)
            .toList()
          ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      } else {
        // No GPS fix available — show everyone who matches the blood
        // group filter, without distance info.
        withDistance =
            donors.map((d) => _DonorWithDistance(d, -1)).toList();
      }

      setState(() => _results = withDistance);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = _myLat != null && _myLng != null
        ? LatLng(_myLat!, _myLng!)
        : const LatLng(24.8607, 67.0011); // fallback: Karachi

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Donors'),
        backgroundColor: AppColors.searchTeal,
        actions: [
          IconButton(
            icon: Icon(_showMap ? Icons.list : Icons.map),
            tooltip: _showMap ? 'Show list' : 'Show map',
            onPressed: () => setState(() => _showMap = !_showMap),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButtonFormField<String?>(
                  value: _bloodGroup,
                  decoration: const InputDecoration(labelText: 'Blood Group'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All')),
                    ...BloodGroups.all.map(
                            (g) => DropdownMenuItem(value: g, child: Text(g))),
                  ],
                  onChanged: (v) {
                    setState(() => _bloodGroup = v);
                    _load();
                  },
                ),
                Row(
                  children: [
                    const Text('Radius:'),
                    Expanded(
                      child: Slider(
                        activeColor: AppColors.searchTeal,
                        value: _radiusKm,
                        min: 1,
                        max: 50,
                        divisions: 49,
                        label: '${_radiusKm.round()} km',
                        onChanged: (v) => setState(() => _radiusKm = v),
                        onChangeEnd: (_) => _load(),
                      ),
                    ),
                    Text('${_radiusKm.round()} km'),
                  ],
                ),
              ],
            ),
          ),
          if (_locationWarning != null)
            Container(
              width: double.infinity,
              color: AppColors.warning.withOpacity(0.15),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(_locationWarning!,
                  style: const TextStyle(fontSize: 12, color: Colors.black87)),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _showMap
                ? Stack(
              children: [
                _buildMap(center),
                if (_results.isEmpty)
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 6),
                        ],
                      ),
                      child: const Text(
                        'No donors found in this area yet — showing your location.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
              ],
            )
                : _results.isEmpty
                ? const Center(child: Text('No donors found nearby'))
                : _buildList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(LatLng center) {
    final markers = <Marker>[
      // Your own position (only if GPS worked)
      if (_myLat != null && _myLng != null)
        Marker(
          point: LatLng(_myLat!, _myLng!),
          width: 44,
          height: 44,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 32),
        ),
      // Every donor that matched the filters
      ...(_results
          .where((d) => d.donor.latitude != null && d.donor.longitude != null)
          .map((d) => Marker(
        point: LatLng(d.donor.latitude!, d.donor.longitude!),
        width: 46,
        height: 46,
        child: Tooltip(
          message:
          '${d.donor.bloodGroup} · ${d.donor.city}${d.distanceKm >= 0 ? " · ${d.distanceKm.toStringAsFixed(1)} km" : ""}',
          child: const Icon(Icons.bloodtype, color: AppColors.searchTeal, size: 34),
        ),
      ))),
    ];

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 12,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.blood_donors_app',
        ),
        MarkerLayer(markers: markers),
      ],
    );
  }

  Widget _buildList() {
    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, i) {
        final item = _results[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.searchTeal.withOpacity(0.12),
              child: Text(item.donor.bloodGroup,
                  style: const TextStyle(
                      color: AppColors.searchTeal, fontWeight: FontWeight.bold)),
            ),
            title: Text(item.donor.city),
            subtitle: Text(item.distanceKm >= 0
                ? '${item.distanceKm.toStringAsFixed(1)} km away · ${item.donor.gender}, ${item.donor.age}'
                : '${item.donor.gender}, ${item.donor.age} · distance unknown'),
            trailing: IconButton(
              icon: const Icon(Icons.call, color: Colors.green),
              onPressed: () {
                // Wire up url_launcher: tel:${item.donor.contactNumber}
              },
            ),
          ),
        );
      },
    );
  }
}

class _DonorWithDistance {
  final Donor donor;
  final double distanceKm; // -1 means "unknown" (no GPS fix)
  _DonorWithDistance(this.donor, this.distanceKm);
}