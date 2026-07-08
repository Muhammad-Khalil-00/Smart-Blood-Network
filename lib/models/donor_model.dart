class Donor {
  final String id; // == profiles.id
  final String bloodGroup;
  final int age;
  final String gender;
  final String city;
  final double? latitude;
  final double? longitude;
  final String contactNumber;
  final DateTime? lastDonationDate;
  final bool isAvailable;
  final bool medicallyEligible;
  final int totalDonations;

  Donor({
    required this.id,
    required this.bloodGroup,
    required this.age,
    required this.gender,
    required this.city,
    this.latitude,
    this.longitude,
    required this.contactNumber,
    this.lastDonationDate,
    this.isAvailable = true,
    this.medicallyEligible = true,
    this.totalDonations = 0,
  });

  bool get isEligibleNow {
    if (lastDonationDate == null) return true;
    final daysSince = DateTime.now().difference(lastDonationDate!).inDays;
    return daysSince >= 90 && medicallyEligible;
  }

  DateTime? get nextEligibleDate =>
      lastDonationDate?.add(const Duration(days: 90));

  factory Donor.fromMap(Map<String, dynamic> map) => Donor(
        id: map['id'] as String,
        bloodGroup: map['blood_group'] as String,
        age: map['age'] as int,
        gender: map['gender'] as String,
        city: map['city'] as String,
        latitude: (map['latitude'] as num?)?.toDouble(),
        longitude: (map['longitude'] as num?)?.toDouble(),
        contactNumber: map['contact_number'] as String,
        lastDonationDate: map['last_donation_date'] != null
            ? DateTime.parse(map['last_donation_date'] as String)
            : null,
        isAvailable: map['is_available'] as bool? ?? true,
        medicallyEligible: map['medically_eligible'] as bool? ?? true,
        totalDonations: map['total_donations'] as int? ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'blood_group': bloodGroup,
        'age': age,
        'gender': gender,
        'city': city,
        'latitude': latitude,
        'longitude': longitude,
        'contact_number': contactNumber,
        'last_donation_date': lastDonationDate?.toIso8601String(),
        'is_available': isAvailable,
        'medically_eligible': medicallyEligible,
        'total_donations': totalDonations,
      };
}
