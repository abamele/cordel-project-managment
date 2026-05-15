import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/material-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class WulhdMaterialInvoiceProvider with ChangeNotifier {
  List<MaterialInvoice> materialInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdMaterialInvoice => MaterialInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdMaterialInvoice => MaterialInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdMaterialInvoice => MaterialInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdMaterialInvoice => MaterialInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getMaterialInvoiceData() async {

    List<MaterialInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdMaterialInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      MaterialInvoice materialInvoice = MaterialInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        companyName: element.get("companyName"),
        productName: element.get("productName"),
        pdfFile: element.get("imageFile"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        comment: element.get("comment"),
      );
      newList.add(materialInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    materialInvoiceDataList = newList;
    notifyListeners();
  }

  List<MaterialInvoice> get getMaterialInvoiceDataList {
    return materialInvoiceDataList;
  }

  Future<void> addMaterialInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdMaterialInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdMaterialInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getMaterialInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }

  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return materialInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKDVRat() {
    return materialInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getTotalAmountWithKDV() {
    return materialInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateMateialInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdMaterialInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdMaterialInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getMaterialInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteMateialInvoice(String returnNo) async {
    try {
      if (!canDeleteWulhdMaterialInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdMaterialInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getMaterialInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
