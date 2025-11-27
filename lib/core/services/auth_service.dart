import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';
import '../../models/workshop_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Register User
  Future<String?> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCredential.user!.uid;

      UserModel user = UserModel(
        uid: uid,
        name: name,
        email: email,
        phone: phone,
        latitude: 0.0,
        longitude: 0.0,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(uid).set(user.toMap());

      return uid;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Registration failed';
    } catch (e) {
      throw 'An error occurred during registration';
    }
  }

  // Register Workshop
  Future<String?> registerWorkshop({
    required String ownerName,
    required String workshopName,
    required String email,
    required String password,
    required String phone,
    required double latitude,
    required double longitude,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCredential.user!.uid;

      WorkshopModel workshop = WorkshopModel(
        workshopId: uid,
        ownerName: ownerName,
        workshopName: workshopName,
        email: email,
        phone: phone,
        latitude: latitude,
        longitude: longitude,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('workshops').doc(uid).set(workshop.toMap());

      return uid;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Registration failed';
    } catch (e) {
      throw 'An error occurred during registration';
    }
  }

  // Login
  Future<String?> login(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user!.uid;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Login failed';
    } catch (e) {
      throw 'An error occurred during login';
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Get User Profile
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch user profile';
    }
  }

  // Get Workshop Profile
  Future<WorkshopModel?> getWorkshopProfile(String workshopId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('workshops').doc(workshopId).get();
      if (doc.exists) {
        return WorkshopModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch workshop profile';
    }
  }
}
