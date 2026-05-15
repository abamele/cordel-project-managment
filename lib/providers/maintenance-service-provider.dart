import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/maintenance-service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/role.dart';
import '../models/users.dart';

class MaintenanceServiceProvider with ChangeNotifier {
  List<MaintenanceService> maintenanceServiceDataList = [];
  Users? _currentUser;

  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewMaintenance => MaintenanceService.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateMaintenance => MaintenanceService.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditMaintenance => MaintenanceService.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteMaintenance => MaintenanceService.canUserPerformAction(_currentUser, Perm.delete);

  getMaintenanceServiceData() async {

    List<MaintenanceService> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("MaintenanceServiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      MaintenanceService maintenanceService = MaintenanceService(
        serviceNo: element.get("serviceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        location: element.get("location"),
        customerName: element.get("customerName"),
        serviceType: element.get("serviceType"),
        action: element.get("action"),
        materialUsed: element.get("materialUsed"),
        persResponsible: element.get("persResponsible"),
        state: element.get("state"),
        comment: element.get("comment"),
      );
      newList.add(maintenanceService);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    maintenanceServiceDataList = newList;
    notifyListeners();
  }

  List<MaintenanceService> get getMaintenanceServiceDataList {
    return maintenanceServiceDataList;
  }

  Future<void> addMaintenanceService(Map<String, dynamic> data) async {
    try {
      if (!canEditMaintenance) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('MaintenanceServiceDB').doc();
        transaction.set(newRef, data);

        // Refresh the data after adding
        await getMaintenanceServiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateMaintenanceService({
    required String serviceNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditMaintenance) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('MaintenanceServiceDB')
            .where('serviceNo', isEqualTo: serviceNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getMaintenanceServiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteMaintenanceService(String serviceNo) async {
    try {
      if (!canDeleteMaintenance) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('MaintenanceServiceDB')
            .where('serviceNo', isEqualTo: serviceNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getMaintenanceServiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
