import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  User? user;
  Map<String, dynamic>? userProfile;

  AuthProvider() {
    _auth.authStateChanges().listen((event) async {
      user = event;
      if (user != null) {
        await _loadUserProfile();
      }
      notifyListeners();
    });
  }

  Future<void> signUp(String email, String password,
      {required String name, String? phone}) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _firestore.collection("users").doc(cred.user!.uid).set({
        "name": name,
        "email": email,
        "phone": phone ?? "",
        "photoUrl": "",
        "createdAt": DateTime.now(),
      });

      await _loadUserProfile();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _loadUserProfile();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    user = null;
    userProfile = null;
    await _auth.signOut();
    notifyListeners();
  }

  Future<void> googleLogin() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final cred = await _auth.signInWithCredential(credential);

      final doc = _firestore.collection("users").doc(cred.user!.uid);
      final snapshot = await doc.get();
      if (!snapshot.exists) {
        await doc.set({
          "name": cred.user!.displayName ?? "",
          "email": cred.user!.email,
          "phone": cred.user!.phoneNumber ?? "",
          "photoUrl": cred.user!.photoURL ?? "",
          "createdAt": DateTime.now(),
        });
      }
      await _loadUserProfile();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfileImage(File file) async {
    if (user == null) return;

    try {
      final ref = _storage.ref().child("profilePics/${user!.uid}.jpg");
      await ref.putFile(file);
      final url = await ref.getDownloadURL();

      await _firestore.collection("users").doc(user!.uid).update({
        "photoUrl": url,
      });

      userProfile?["photoUrl"] = url;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _loadUserProfile() async {
    if (user == null) return;
    final doc = await _firestore.collection("users").doc(user!.uid).get();
    userProfile = doc.data();
    notifyListeners();
  }
}
