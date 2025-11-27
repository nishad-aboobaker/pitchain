import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new booking
  Future<String> createBooking({
    required String userId,
    required String workshopId,
    required String vehicleModel,
    required String problem,
    required List<String> images,
    required double distance,
  }) async {
    try {
      DocumentReference docRef = await _firestore.collection('bookings').add({
        'userId': userId,
        'workshopId': workshopId,
        'vehicleModel': vehicleModel,
        'problem': problem,
        'images': images,
        'distance': distance,
        'status': 'pending',
        'timestamp': DateTime.now().toIso8601String(),
        'updatedAt': null,
      });
      return docRef.id;
    } catch (e) {
      throw 'Failed to create booking';
    }
  }

  // Get bookings for a user
  Future<List<BookingModel>> getUserBookings(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw 'Failed to fetch user bookings';
    }
  }

  // Get bookings for a workshop
  Future<List<BookingModel>> getWorkshopBookings(String workshopId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .where('workshopId', isEqualTo: workshopId)
          .orderBy('timestamp', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw 'Failed to fetch workshop bookings';
    }
  }

  // Update booking status
  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': status,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw 'Failed to update booking status';
    }
  }

  // Get booking by ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('bookings').doc(bookingId).get();
      if (doc.exists) {
        return BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch booking';
    }
  }

  // Stream bookings for real-time updates (User)
  Stream<List<BookingModel>> streamUserBookings(String userId) {
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Stream bookings for real-time updates (Workshop)
  Stream<List<BookingModel>> streamWorkshopBookings(String workshopId) {
    return _firestore
        .collection('bookings')
        .where('workshopId', isEqualTo: workshopId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}
