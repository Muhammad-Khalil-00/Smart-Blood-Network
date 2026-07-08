import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';
import '../../models/blood_request_model.dart';
import 'supabase_service.dart';

/// Handles emergency blood request CRUD + realtime subscription,
/// which powers the "instant notification" requirement.
class RequestRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<BloodRequest> createRequest(BloodRequest request) async {
    final data = await _client
        .from(SupabaseTables.bloodRequests)
        .insert(request.toInsertMap())
        .select()
        .single();
    return BloodRequest.fromMap(data);
  }

  Future<List<BloodRequest>> getActiveRequests() async {
    final data = await _client
        .from(SupabaseTables.bloodRequests)
        .select()
        .eq('status', RequestStatus.pending)
        .order('created_at', ascending: false);
    return (data as List).map((e) => BloodRequest.fromMap(e)).toList();
  }

  Future<List<BloodRequest>> getMyRequests(String userId) async {
    final data = await _client
        .from(SupabaseTables.bloodRequests)
        .select()
        .eq('requester_id', userId)
        .order('created_at', ascending: false);
    return (data as List).map((e) => BloodRequest.fromMap(e)).toList();
  }

  Future<void> updateStatus(String requestId, String status) async {
    await _client
        .from(SupabaseTables.bloodRequests)
        .update({'status': status}).eq('id', requestId);
  }

  /// Realtime stream of new emergency requests — used to trigger
  /// in-app + push notifications for eligible nearby donors.
  Stream<List<Map<String, dynamic>>> watchNewRequests() {
    return _client
        .from(SupabaseTables.bloodRequests)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }
}
