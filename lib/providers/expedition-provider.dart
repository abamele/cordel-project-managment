import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import '../models/meeting.dart';
import '../models/role.dart';
import '../models/users.dart';

class ExpeditionProvider with ChangeNotifier {
  List<Meeting> meetingModelDataList = [];
  bool isLoading = false;
  final Map<String, Color> _eventColors = {}; // Stores colors for each event
  Users? _currentUser;
  int _totalExpedition = 0;

  int get totalExpedition => _totalExpedition;

  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewExpedition => Meeting.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateExpedition => Meeting.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditExpedition => Meeting.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteExpedition => Meeting.canUserPerformAction(_currentUser, Perm.delete);

  Future<void> getMeetingData() async {
    try {
      if (!canViewExpedition) {
        throw Exception('User does not have permission to edit offers');
      }
      isLoading = true;

      List<Meeting> newList = [];
      QuerySnapshot reviewServiceValue =
      await FirebaseFirestore.instance.collection("ExpeditionDB").get();

      for (var element in reviewServiceValue.docs) {
        try {
          Timestamp? fromTimestamp = element.get("from") as Timestamp?;
          Timestamp? toTimestamp = element.get("to") as Timestamp?;

          if (fromTimestamp == null || toTimestamp == null) {
            print("Skipping document ${element.id} - missing date fields");
            continue;
          }

          Meeting meeting = Meeting(
            eventID: element.id,
            eventName: element.get("eventName") as String? ?? 'No Name',
            from: fromTimestamp.toDate(),
            to: toTimestamp.toDate(),
            isAllDay: element.get("isAllDay") as bool? ?? false,
            address: element.get("address") as String? ?? '',
            contactPerson: element.get("contactPerson") as String? ?? '',
            projectType: element.get("projectType") as String? ?? '',
            comment: element.get("comment") as String? ?? '',
          );

          newList.add(meeting);
          notifyListeners();
        } catch (e) {
          print("Error processing document ${element.id}: $e");
        }
      }

      meetingModelDataList = newList;
       //Toplam keşif sayısını güncelle
      _totalExpedition = meetingModelDataList.length;
    } catch (e) {
      print("Error fetching meetings: $e");
    } finally {
      isLoading = false;
    }
  }

  // Get color for an event (generates new one if doesn't exist)
  Color getEventColor(String eventId) {
    return _eventColors.putIfAbsent(eventId, () => _generateVibrantColor());
  }

  // Generates a vibrant color
  Color _generateVibrantColor() {
    final random = Random();
    // Generate colors in the vibrant range (avoiding dull colors)
    return Color.fromRGBO(
      100 + random.nextInt(156), // R: 100-255
      100 + random.nextInt(156), // G: 100-255
      100 + random.nextInt(156), // B: 100-255
      0.8, // Slightly transparent
    );
  }

  Future<void> addMeeting(Map<String, dynamic> data) async {
    try {
      if (!canCreateExpedition) {
        throw Exception('User does not have permission to edit offers');
      }
      if (data['from'] == null || data['to'] == null || data['eventName'] == null) {
        throw Exception('Required fields (from, to, eventName) are missing');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('ExpeditionDB').doc();
        transaction.set(newRef, {
          'eventId': newRef.id,
          'eventName': data['eventName'],
          'from': data['from'],
          'to': data['to'],
          'isAllDay': data['isAllDay'] ?? false,
          'address': data['address'] ?? '',
          'contactPerson': data['contactPerson'] ?? '',
          'projectType': data['projectType'] ?? '',
          'comment': data['comment'] ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        });

        await getMeetingData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> updateMeeting({
    required String eventId,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditExpedition) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('ExpeditionDB')
            .where('eventId', isEqualTo: eventId)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getMeetingData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }

  }

  Future<void> deleteMeeting(String eventId) async {
    try {
      if (!canDeleteExpedition) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('ExpeditionDB')
            .where('eventId', isEqualTo: eventId)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }
          // Remove color cache
        _eventColors.remove(eventId);
        // Refresh the data after deleting
        await getMeetingData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Optional: Call this if you want to refresh all colors
  void refreshColors() {
    _eventColors.clear();
    notifyListeners();
  }
}