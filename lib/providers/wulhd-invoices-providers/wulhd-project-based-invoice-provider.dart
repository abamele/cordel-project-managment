import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/project-based-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class WulhdProjectBasedInvoiceProvider with ChangeNotifier {
  List<ProjectBasedInvoice> wulhdProjectBasedInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdProjectBasedInvoice => ProjectBasedInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdProjectBasedInvoice => ProjectBasedInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdProjectBasedInvoice => ProjectBasedInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdProjectBasedInvoice => ProjectBasedInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getWulhdProjectBasedInvoiceData() async {
    List<ProjectBasedInvoice> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdProjectBasedInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      ProjectBasedInvoice projectBasedInvoice = ProjectBasedInvoice(
        //projeID: element.get("projeID"),
        invoiceNo: element.get("invoiceNo"),
        projectName: element.get("projectName"),
        companyName: element.get("companyName"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        taxNoOrTCNo: element.get("taxNoOrTCNo"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        file: element.get("file"),
        comment: element.get("comment"),

      );
      newList.add(projectBasedInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    wulhdProjectBasedInvoiceDataList = newList;
    notifyListeners();
  }

  List<ProjectBasedInvoice> get getWulhdProjectBasedInvoiceDataList {
    return wulhdProjectBasedInvoiceDataList;
  }

  Future<void> addWulhdProjectBasedInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdProjectBasedInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdProjectBasedInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getWulhdProjectBasedInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return wulhdProjectBasedInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKdvRat() {
    return wulhdProjectBasedInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getAmountWithKDV() {
    return wulhdProjectBasedInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateWulhdProjectBasedInvoice({
    required String invoiceNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdProjectBasedInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdProjectBasedInvoiceDB')
            .where('invoiceNo', isEqualTo: invoiceNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getWulhdProjectBasedInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteWulhdProjectBasedInvoice(String invoiceNo) async {

      try {
        if (!canDeleteWulhdProjectBasedInvoice) {
          throw Exception('User does not have permission to delete');
        }
        await FirebaseFirestore.instance.runTransaction((transaction) async {
          // First find the document with matching id within the transaction
          final querySnapshot = await FirebaseFirestore.instance
              .collection('WulhdProjectBasedInvoiceDB')
              .where('invoiceNo', isEqualTo: invoiceNo)
              .get();

          // Delete all matching documents within the transaction
          for (final doc in querySnapshot.docs) {
            transaction.delete(doc.reference);
          }

          // Refresh the data after deleting
          await getWulhdProjectBasedInvoiceData();
        });
      } on FirebaseAuthException catch (e) {
        print('Hata: ${e.message}');
      }
  }
}
