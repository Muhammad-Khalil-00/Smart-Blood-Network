import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/donor_repository.dart';
import '../models/donor_model.dart';

final donorRepositoryProvider = Provider<DonorRepository>((ref) => DonorRepository());

final nearbyDonorsProvider =
    FutureProvider.family<List<Donor>, String?>((ref, bloodGroup) async {
  final repo = ref.watch(donorRepositoryProvider);
  return repo.searchDonors(bloodGroup: bloodGroup);
});
