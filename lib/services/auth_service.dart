import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
    required String studentId,
    required String program,
    required int year,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    final userModel = UserModel(
      uid: user.uid,
      email: email,
      fullName: fullName,
      studentId: studentId,
      program: program,
      year: year,
      createdAt: DateTime.now(),
    );
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set(userModel.toJson());
    return userModel;
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(credential.user!.uid)
        .get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromJson(doc.data()!);
  }

  Future<UserModel?> fetchCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data()!);
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> updateProfile(UserModel updated) async {
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(updated.uid)
        .update(updated.toJson());
  }

  Future<void> updateProfilePhoto(String uid, String photoUrl) async {
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .update({'photoUrl': photoUrl});
  }

  Future<String> uploadProfilePhoto(String uid, String filePath) async {
    final ref =
        FirebaseStorage.instance.ref('profile_images/$uid.jpg');
    await ref.putFile(File(filePath));
    return ref.getDownloadURL();
  }

  Future<void> updateProfilePhotoBase64(String uid, String base64Image) async {
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .update({'profileImageBase64': base64Image});
  }
}
