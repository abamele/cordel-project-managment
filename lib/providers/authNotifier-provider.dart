import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/role.dart';
import '../models/role.dart' as role_model;
import '../models/users.dart';

class AuthNotifier with ChangeNotifier {
  User? _user;
  Users? _userDetails;
  bool _isSignedOut = false;
  StreamSubscription? _userChangesSubscription;
  StreamSubscription<User?>? _authStateSubscription;
  StreamSubscription<DocumentSnapshot>? _userDataSubscription;
  bool _isInitialized = false;

  User? get user => _user;
  Users? get userDetails => _userDetails;
  bool get isSignedOut => _isSignedOut;
  bool get isInitialized => _isInitialized;

  // Get user role
  Role? get userRole => _userDetails?.role;

  // Check if user has specific permissions
  bool hasPermission(role_model.Module module, role_model.Perm perm) {
    if (_userDetails == null) return false;

    return false;
  }

  // Kullanıcı rolünü kontrol et
  bool hasRole(role_model.Role role) {
    return _userDetails?.role == role;
  }

  void setUser(User? user) {
    _user = user;
    //_isSignedOut = user == null;
    notifyListeners();
  }

  void setUserDetails(Users? userDetails) {
    _userDetails = userDetails;
    _isInitialized = true;
    notifyListeners();
  }

  // Start listening to user changes
  void startListeningToUserChanges() {
    // Önce mevcut listener'ları temizle
    stopListeningToUserChanges();

    // Auth state değişikliklerini dinle
    _authStateSubscription = FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null && _user?.uid != user.uid) {
        setUser(user);
        _fetchUserDetails(user.uid);
      } else if (user == null) {
        clearAllData();
      }
    });
  }

  // Kullanıcı detaylarını getir
  Future<void> _fetchUserDetails(String userId) async {
    try {
      print('Debug: Fetching user details for: $userId');

      DocumentSnapshot document = await FirebaseFirestore.instance
          .collection('UsersDB')
          .doc(userId)
          .get();

      if (document.exists) {
        Users userDetails = Users.fromMap(document.data() as Map<String, dynamic>);
        setUserDetails(userDetails);
        print('Debug: User details loaded successfully');
      } else {
        print('Debug: User document does not exist');
        clearAllData();
      }
    } catch (e) {
      print('Error fetching user details: $e');
      clearAllData();
    }
  }
  // Mevcut kullanıcıyı initialize et
  Future<void> initializeCurrentUser() async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        setUser(currentUser);
        await _fetchUserDetails(currentUser.uid);
      } else {
        _isInitialized = true;
        notifyListeners();
      }
    } catch (e) {
      print('Error initializing current user: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Stop listening to user changes
  // Listener'ları durdur
  void stopListeningToUserChanges() {
    _authStateSubscription?.cancel();
    _userDataSubscription?.cancel();
    _authStateSubscription = null;
    _userDataSubscription = null;
  }

  // Tüm verileri temizle
  void clearAllData() {
    _user = null;
    _userDetails = null;
    _isInitialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    stopListeningToUserChanges();
    super.dispose();
  }

}