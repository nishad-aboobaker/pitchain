class BookingModel {
  final String bookingId;
  final String userId;
  final String workshopId;
  final String vehicleModel;
  final String problem;
  final List<String> images;
  final double distance;
  final String status; // pending, accepted, rejected, in_progress, completed
  final DateTime timestamp;
  final DateTime? updatedAt;

  BookingModel({
    required this.bookingId,
    required this.userId,
    required this.workshopId,
    required this.vehicleModel,
    required this.problem,
    required this.images,
    required this.distance,
    this.status = 'pending',
    required this.timestamp,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'userId': userId,
      'workshopId': workshopId,
      'vehicleModel': vehicleModel,
      'problem': problem,
      'images': images,
      'distance': distance,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    return BookingModel(
      bookingId: id,
      userId: map['userId'] ?? '',
      workshopId: map['workshopId'] ?? '',
      vehicleModel: map['vehicleModel'] ?? '',
      problem: map['problem'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      distance: map['distance']?.toDouble() ?? 0.0,
      status: map['status'] ?? 'pending',
      timestamp: map['timestamp'] != null 
          ? DateTime.parse(map['timestamp']) 
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.parse(map['updatedAt']) 
          : null,
    );
  }
}
