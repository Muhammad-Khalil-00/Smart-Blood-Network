class HospitalOrBank {
  final String id;
  final String name;
  final String type; // hospital | blood_bank
  final String address;
  final String? contactNumber;
  final double latitude;
  final double longitude;

  HospitalOrBank({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    this.contactNumber,
    required this.latitude,
    required this.longitude,
  });

  factory HospitalOrBank.fromMap(Map<String, dynamic> map) => HospitalOrBank(
        id: map['id'] as String,
        name: map['name'] as String,
        type: map['type'] as String? ?? 'hospital',
        address: map['address'] as String,
        contactNumber: map['contact_number'] as String?,
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
      );
}
