class WorkshopModel {
  final String workshopId;
  final String ownerName;
  final String workshopName;
  final String email;
  final String phone;
  final double latitude;
  final double longitude;
  final double rating;
  final int rejectionLimit;
  final int rejectionCount;
  final DateTime createdAt;

  WorkshopModel({
    required this.workshopId,
    required this.ownerName,
    required this.workshopName,
    required this.email,
    required this.phone,
    required this.latitude,
    required this.longitude,
    this.rating = 0.0,
    this.rejectionLimit = 3,
    this.rejectionCount = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'workshopId': workshopId,
      'ownerName': ownerName,
      'workshopName': workshopName,
      'email': email,
      'phone': phone,
      'location': {'lat': latitude, 'long': longitude},
      'rating': rating,
      'rejectionLimit': rejectionLimit,
      'rejectionCount': rejectionCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WorkshopModel.fromMap(Map<String, dynamic> map, String id) {
    return WorkshopModel(
      workshopId: id,
      ownerName: map['ownerName'] ?? '',
      workshopName: map['workshopName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      latitude: map['location']?['lat']?.toDouble() ?? 0.0,
      longitude: map['location']?['long']?.toDouble() ?? 0.0,
      rating: map['rating']?.toDouble() ?? 0.0,
      rejectionLimit: map['rejectionLimit'] ?? 3,
      rejectionCount: map['rejectionCount'] ?? 0,
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : DateTime.now(),
    );
  }
}
