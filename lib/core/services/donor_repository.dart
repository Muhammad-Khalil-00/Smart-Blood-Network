import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';
import '../../models/donor_model.dart';
import 'supabase_service.dart';

/// All read/write operations for donors, using PostGIS-free
/// bounding-box + Haversine filtering (good enough at city scale
/// and works on Supabase's Free tier without extra extensions).
class DonorRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<void> upsertDonorProfile(Donor donor) async {
    await _client.from(SupabaseTables.donors).upsert(donor.toMap());
  }

  Future<Donor?> getMyDonorProfile(String userId) async {
    final data = await _client
        .from(SupabaseTables.donors)
        .select()
        .eq('id', userId)
        .maybeSingle();
    return data == null ? null : Donor.fromMap(data);
  }

  /// Fetches donors filtered by blood group and availability.
  /// Distance filtering happens client-side via LocationService
  /// since it needs the user's live position.
  Future<List<Donor>> searchDonors({
    String? bloodGroup,
    bool onlyAvailable = true,
  }) async {
    var query = _client.from(SupabaseTables.donors).select();
    if (bloodGroup != null && bloodGroup.isNotEmpty) {
      query = query.eq('blood_group', bloodGroup);
    }
    if (onlyAvailable) {
      query = query.eq('is_available', true);
    }
    final data = await query;
    return (data as List).map((e) => Donor.fromMap(e)).toList();
  }

  Future<void> setAvailability(String userId, bool available) async {
    await _client
        .from(SupabaseTables.donors)
        .update({'is_available': available}).eq('id', userId);
  }

  /// Logs a new donation, then bumps the donor's total_donations
  /// count and last_donation_date so eligibility calculations stay
  /// in sync (used by DonationHistoryScreen's "Log Donation" flow).
  Future<void> recordDonation({
    required String donorId,
    required DateTime donationDate,
    required String location,
    required int units,
  }) async {
    await _client.from(SupabaseTables.donations).insert({
      'donor_id': donorId,
      'donation_date': donationDate.toIso8601String().split('T').first,
      'location': location,
      'units': units,
    });

    final donor = await getMyDonorProfile(donorId);
    await _client.from(SupabaseTables.donors).update({
      'last_donation_date': donationDate.toIso8601String().split('T').first,
      'total_donations': (donor?.totalDonations ?? 0) + 1,
    }).eq('id', donorId);
  }
}
