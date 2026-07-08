import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/request_repository.dart';
import '../models/blood_request_model.dart';

final requestRepositoryProvider =
    Provider<RequestRepository>((ref) => RequestRepository());

final activeRequestsProvider = FutureProvider<List<BloodRequest>>((ref) {
  return ref.watch(requestRepositoryProvider).getActiveRequests();
});
