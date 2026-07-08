class BloodRequest {
  final String id;
  final String requesterId;
  final String bloodGroup;
  final int unitsRequired;
  final String hospitalName;
  final String hospitalAddress;
  final String? notes;
  final String urgency;
  final String status;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  BloodRequest({
    required this.id,
    required this.requesterId,
    required this.bloodGroup,
    required this.unitsRequired,
    required this.hospitalName,
    required this.hospitalAddress,
    this.notes,
    required this.urgency,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
  });

  factory BloodRequest.fromMap(Map<String, dynamic> map) => BloodRequest(
        id: map['id'] as String,
        requesterId: map['requester_id'] as String,
        bloodGroup: map['blood_group'] as String,
        unitsRequired: map['units_required'] as int,
        hospitalName: map['hospital_name'] as String,
        hospitalAddress: map['hospital_address'] as String,
        notes: map['notes'] as String?,
        urgency: map['urgency'] as String? ?? 'normal',
        status: map['status'] as String? ?? 'pending',
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  Map<String, dynamic> toInsertMap() => {
        'requester_id': requesterId,
        'blood_group': bloodGroup,
        'units_required': unitsRequired,
        'hospital_name': hospitalName,
        'hospital_address': hospitalAddress,
        'notes': notes,
        'urgency': urgency,
        'status': status,
        'latitude': latitude,
        'longitude': longitude,
      };
}
