/// Central place for table names, enums, and static app values.
/// Keeping these in one file avoids magic strings scattered across the app.
class SupabaseTables {
  static const profiles = 'profiles';
  static const donors = 'donors';
  static const bloodRequests = 'blood_requests';
  static const requestResponses = 'request_responses';
  static const donations = 'donations';
  static const hospitals = 'hospitals';
  static const bloodBanks = 'blood_banks';
  static const favorites = 'favorites';
  static const notifications = 'notifications';
}

class BloodGroups {
  static const List<String> all = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];
}

class UserRole {
  static const donor = 'donor';
  static const patient = 'patient';
  static const hospital = 'hospital';
  static const admin = 'admin';
}

class RequestStatus {
  static const pending = 'pending';
  static const accepted = 'accepted';
  static const fulfilled = 'fulfilled';
  static const expired = 'expired';
  static const cancelled = 'cancelled';
}

class UrgencyLevel {
  static const critical = 'critical';
  static const high = 'high';
  static const normal = 'normal';
}

class AppConstants {
  static const appName = 'Smart Blood & Emergency Donor Network';
  static const minDonorAge = 18;
  static const maxDonorAge = 65;
  static const donationEligibilityGapDays = 90; // ~3 months between donations
  static const defaultSearchRadiusKm = 15.0;
}
