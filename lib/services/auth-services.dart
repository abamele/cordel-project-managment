import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:provider/provider.dart';

import '../models/role.dart';
import '../models/users.dart';
import '../providers/authNotifier-provider.dart';
import '../providers/mainscreen-change-notifier.dart';
import '../providers/user-role-provider.dart';

class Authentication {
  FirebaseAuth auth = FirebaseAuth.instance;

  // Login with enhanced error handling and role checking
  Future<void> login(
      Users users,
      AuthNotifier authNotifier,
      BuildContext context,
      VoidCallback onRedirect
      ) async {
    try {
      //print('Debug: Starting login process for ${users.email}');

      // Stop any existing listener first
      authNotifier.stopListeningToUserChanges();
      //print('Debug: Previous listeners stopped');

      UserCredential result = await auth.signInWithEmailAndPassword(
        email: users.email.toString().trim(),
        password: users.password.toString().trim(),
      );

      if (result.user != null) {
        //print('Debug: Firebase auth successful, user ID: ${result.user!.uid}');

        authNotifier.setUser(result.user);
        await getUserDetails(authNotifier, context);

        if (authNotifier.userDetails?.active == false) {
          print('Debug: User account is inactive');
          await auth.signOut();
          authNotifier.clearAllData();
          // ... error handling
          return;
        }

        // Only navigate after userDetails is fully set
        final role = authNotifier.userDetails?.role;
        if (role != null) {
          authNotifier.startListeningToUserChanges();
          navigateBasedOnRole(context, role);
        } else {
          print('Error: Role is null after fetching user details');
        }

      } else {
        print('Debug: No user returned from Firebase auth');
        await auth.signOut();
        authNotifier.clearAllData();
      }

    } on FirebaseAuthException catch (e) {
      print('Error during login: $e');
      if (e.code == 'invalid-credential'){
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text(
              "E-posta veya şifre hatalı. Lütfen tekrar deneyin.",
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      }
      authNotifier.stopListeningToUserChanges();

    }
  }


  // Enhanced user details fetching with role information
  Future<void> getUserDetails(AuthNotifier authNotifier, BuildContext context) async {
    try {
      if (authNotifier.user?.uid == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text("Kullanıcı kimliği bulunamadı."),
          ),
        );
        return;
      }

      DocumentSnapshot document = await FirebaseFirestore.instance
          .collection('UsersDB')
          .doc(authNotifier.user!.uid)
          .get();

      if (document.exists) {
        Users userDetails = Users.fromMap(document.data() as Map<String, dynamic>);
        // Check if user account is active
        if (userDetails.active == false) {
          throw Exception("Hesabınız devre dışı bırakılmış");
        }
        Hive.box("userbox").putAll({"name": userDetails.name});

        authNotifier.setUserDetails(userDetails);

        // Update last login timestamp
        await updateLastLogin(authNotifier.user!.uid);

        // Navigate based on user role
        navigateBasedOnRole(context, userDetails.role);

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text("Kullanıcı bilgileri bulunamadı."),
          ),
        );
        //throw Exception("Kullanıcı bilgileri bulunamadı");
      }

    } catch (e) {
      await auth.signOut();
      authNotifier.clearAllData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(e.toString()),
        ),
      );
    }
  }

  // Update last login timestamp
  Future<void> updateLastLogin(String userId) async {
    try {
      await FirebaseFirestore.instance
          .collection('UsersDB')
          .doc(userId)
          .update({
        'lastLogin': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Last login update error: $e");
    }
  }

  // Navigate based on user role - REMOVED UNDERSCORE TO MAKE IT PUBLIC
  void navigateBasedOnRole(BuildContext context, Role? role) {
    final String routeName = _getRouteForRole(role);
    //print('Debug: Navigating to $routeName for role: ${role?.name}');

    // Reset MainScreenController here
    final mainScreenController = Provider.of<MainScreenController>(context, listen: false);
    mainScreenController.setSelectedIndex(0);
    mainScreenController.clearDetailScreen();

    Navigator.of(context).pushNamedAndRemoveUntil(
      routeName,
          (Route<dynamic> route) => false,
    );
  }

  String _getRouteForRole(Role? role) {
    switch (role) {
      case Role.admin: return '/admin-dashboard';
      case Role.manager: return '/manager-dashboard';
      case Role.technician: return '/technician-dashboard';
      case Role.purchasing: return '/purchasing-dashboard';
      case Role.accounting: return '/accounting-dashboard';
      case Role.internal: return '/internal-dashboard';
      default: return '/login';
    }
  }

  // Upload user data with role information
  Future<bool> uploadUserData(Users users) async {
    User? currentUser = auth.currentUser;
    users.uuid = currentUser!.uid;

    try {
      await FirebaseFirestore.instance
          .collection('UsersDB')
          .doc(currentUser.uid)
          .set(users.toMap());

      return true;
    } catch (e) {
      print("Upload error: $e");
      return false;
    }
  }

  Future<User?> createAuthUser(String email, String password) async {
    try {
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception('Parola çok zayıf. Lütfen daha güçlü bir parola kullanın.');
      } else if (e.code == 'email-already-in-use') {
        throw Exception('Bu e-posta adresi zaten kullanılıyor.');
      } else {
        throw Exception('Kullanıcı oluşturulurken hata oluştu: ${e.message}');
      }
    } catch (e) {
      throw Exception('Kullanıcı oluşturulamadı: $e');
    }
  }

  // Initialize current user with role check
  Future<void> initializeCurrentUser(AuthNotifier authNotifier, BuildContext context) async {
    User? user = auth.currentUser;

    if (user != null) {
      authNotifier.setUser(user);
      await getUserDetails(authNotifier, context);

      // Start listener for persisted user
      authNotifier.startListeningToUserChanges();
    }
  }

  // Call this when user logs out
  Future<void> signOut(BuildContext context) async {
    try {
      final authNotifier = Provider.of<AuthNotifier>(context, listen: false);
      final mainScreenController = Provider.of<MainScreenController>(context, listen: false);

      //print('Debug: Starting signout process');

      // 1. Stop listener first
      authNotifier.stopListeningToUserChanges();
      //print('Debug: Listener stopped');

      // 2. Sign out from Firebase Auth
      await auth.signOut();
      print('Debug: Firebase auth signed out');

      // 3. Clear all user data from notifier
      authNotifier.clearAllData();
      print('Debug: AuthNotifier data cleared');

      // 4. Reset MainScreenController index
      mainScreenController.setSelectedIndex(0);
      mainScreenController.clearDetailScreen(); // optional, if you track detail screen

      // 5. Navigate to login
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
            (Route<dynamic> route) => false,
      );

      print('Debug: Signout process completed successfully');

    } catch (e) {
      print('Error during signout: $e');
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
            (Route<dynamic> route) => false,
      );
    }
  }

  void navigateToPage(BuildContext context, String routeName) {
    Navigator.pushNamedAndRemoveUntil(context, routeName, (route) => false);
  }
}