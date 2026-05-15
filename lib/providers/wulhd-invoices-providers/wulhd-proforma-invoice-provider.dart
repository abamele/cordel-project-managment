import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/proforma-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class WulhdProformaInvoiceProvider with ChangeNotifier {
  List<ProformaInvoice> wulhdProformaInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdProformaInvoice => ProformaInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdProformaInvoice => ProformaInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdProformaInvoice => ProformaInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdProformaInvoice => ProformaInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getWulhdProformaInvoiceData() async {

    List<ProformaInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdProformaInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      ProformaInvoice proformaInvoice = ProformaInvoice(
        proformaNo: element.get("proformaNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        customerName: element.get("customerName"),
        customerAdresse: element.get("customerAdresse"),
        unitPrice: element.get("unitPrice"),
        quantity: element.get("quantity"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        validity: element.get("validity"),
        comment: element.get("comment"),
      );
      newList.add(proformaInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    wulhdProformaInvoiceDataList = newList;
    notifyListeners();
  }

  List<ProformaInvoice> get getWulhdProformaInvoiceDataList {
    return wulhdProformaInvoiceDataList;
  }

  Future<void> addWulhdProformaInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdProformaInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdProformaInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getWulhdProformaInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getUnitPrice() {
    return wulhdProformaInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.unitPrice ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKdvRat() {
    return wulhdProformaInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getAmountWithKDV() {
    return wulhdProformaInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateWulhdProformaInvoice({
    required String proformaNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdProformaInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdProformaInvoiceDB')
            .where('proformaNo', isEqualTo: proformaNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getWulhdProformaInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteWulhdProformaInvoice(String proformaNo) async {
    try {
      if (!canDeleteWulhdProformaInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdProformaInvoiceDB')
            .where('proformaNo', isEqualTo: proformaNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getWulhdProformaInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
