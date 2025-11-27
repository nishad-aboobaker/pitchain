import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/workshop_model.dart';

class WorkshopService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all workshops
  Future<List<WorkshopModel>> getAllWorkshops() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('workshops').get();
      return snapshot.docs
          .map((doc) => WorkshopModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw 'Failed to fetch workshops';
    }
  }

  // Get workshop by ID
  Future<WorkshopModel?> getWorkshopById(String workshopId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('workshops').doc(workshopId).get();
      if (doc.exists) {
        return WorkshopModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch workshop';
    }
  }

  // Update workshop rejection count
  Future<void> incrementRejectionCount(String workshopId) async {
    try {
      DocumentReference workshopRef = _firestore.collection('workshops').doc(workshopId);
      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(workshopRef);
        if (snapshot.exists) {
          int currentCount = snapshot.get('rejectionCount') ?? 0;
          transaction.update(workshopRef, {'rejectionCount': currentCount + 1});
        }
      });
    } catch (e) {
      throw 'Failed to update rejection count';
    }
  }

  // Check if workshop can reject more bookings
  Future<bool> canReject(String workshopId) async {
    try {
      WorkshopModel? workshop = await getWorkshopById(workshopId);
      if (workshop != null) {
        return workshop.rejectionCount < workshop.rejectionLimit;
      }
      return false;
    } catch (e) {
      throw 'Failed to check rejection limit';
    }
  }
}
