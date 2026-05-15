import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/abone-invoice.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/maintenance-service-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class CordelOutgoingMaintenanceServiceInvoiceProvider with ChangeNotifier {
  List<MaintenanceServiceInvoice> maintenanceServiceInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewCordelOutgoingMaintenanceServiceInvoice => MaintenanceServiceInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateCordelOutgoingMaintenanceServiceInvoice => MaintenanceServiceInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditCordelOutgoingMaintenanceServiceInvoice => MaintenanceServiceInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteCordelOutgoingMaintenanceServiceInvoice => MaintenanceServiceInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getMaintenanceServiceInvoiceData() async {

    List<MaintenanceServiceInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelOutgoingMaintenanceServiceInvoice")
        .get();
    reviewServiceValue.docs.forEach((element) {
      MaintenanceServiceInvoice maintenanceServiceInvoice = MaintenanceServiceInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        companyName: element.get("companyName"),
        serviceType: element.get("serviceType"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        pdfFile: element.get("imageFile"),
        comment: element.get("comment"),
      );
      newList.add(maintenanceServiceInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    maintenanceServiceInvoiceDataList = newList;
    notifyListeners();
  }

  List<MaintenanceServiceInvoice> get getMaintenanceServiceInvoiceDataList {
    return maintenanceServiceInvoiceDataList;
  }

  Future<void> addMaintenanceServiceInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateCordelOutgoingMaintenanceServiceInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelOutgoingMaintenanceServiceInvoice').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getMaintenanceServiceInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }

  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return maintenanceServiceInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKDVRat() {
    return maintenanceServiceInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getTotalAmountWithKDV() {
    return maintenanceServiceInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateMaintenanceServiceInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditCordelOutgoingMaintenanceServiceInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelOutgoingMaintenanceServiceInvoice')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getMaintenanceServiceInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteMaintenanceServiceInvoice(String returnNo) async {
    try {
      if (!canDeleteCordelOutgoingMaintenanceServiceInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelOutgoingMaintenanceServiceInvoice')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getMaintenanceServiceInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
