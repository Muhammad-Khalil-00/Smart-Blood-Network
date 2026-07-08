class Donation {
  final String id;
  final String donorId;
  final DateTime donationDate;
  final String location;
  final int units;

  Donation({
    required this.id,
    required this.donorId,
    required this.donationDate,
    required this.location,
    required this.units,
  });

  factory Donation.fromMap(Map<String, dynamic> map) => Donation(
        id: map['id'] as String,
        donorId: map['donor_id'] as String,
        donationDate: DateTime.parse(map['donation_date'] as String),
        location: map['location'] as String? ?? '',
        units: map['units'] as int? ?? 1,
      );
}
