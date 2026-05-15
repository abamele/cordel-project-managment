import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/abone-invoice.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/franchise-invoice.dart';
import '../../models/maintenance-service-invoice.dart';
import '../../models/material-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class WulhdFranchiseInvoiceProvider with ChangeNotifier {
  List<FranchiseInvoice> franchiseInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdFranchiseInvoice => FranchiseInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdFranchiseInvoice => FranchiseInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdFranchiseInvoice => FranchiseInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdFranchiseInvoice => FranchiseInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getFranchiseInvoiceData() async {

    List<FranchiseInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdFranchiseInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      FranchiseInvoice franchiseInvoice = FranchiseInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        companyName: element.get("companyName"),
        franchiseStartDate: element.get("franchiseStartDate"),
        franchiseEndDate: element.get("franchiseEndDate"),
        franchiseType: element.get("franchiseType"),
        pdfFile: element.get("imageFile"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        comment: element.get("comment"),
      );
      newList.add(franchiseInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    franchiseInvoiceDataList = newList;
    notifyListeners();
  }

  List<FranchiseInvoice> get getFranchiseInvoiceDataList {
    return franchiseInvoiceDataList;
  }

  Future<void> addFranchiseInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdFranchiseInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdFranchiseInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getFranchiseInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }

  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return franchiseInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKDVRat() {
    return franchiseInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getTotalAmountWithKDV() {
    return franchiseInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateFranchiseInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdFranchiseInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdFranchiseInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getFranchiseInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteFranchiseInvoice(String returnNo) async {
    try {
      if (!canDeleteWulhdFranchiseInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdFranchiseInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getFranchiseInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
