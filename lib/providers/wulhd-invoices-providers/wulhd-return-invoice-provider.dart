import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/return-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class WulhdReturnInvoiceProvider with ChangeNotifier {
  List<ReturnInvoice> wulhdReturnInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getWulhdReturnInvoiceData() async {
    List<ReturnInvoice> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdReturnInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      ReturnInvoice returnInvoice = ReturnInvoice(
        //returnInvoiceID: element.get("returnInvoiceID"),
        returnNo: element.get("returnNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        invoiceNo: element.get("invoiceNo"),
        companyName: element.get("companyName"),
        materialName: element.get("materialName"),
        unitPrice: element.get("unitPrice"),
        quantity: element.get("quantity"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        //methodOfPayment: element.get("methodOfPayment"),
        returnCause: element.get("returnCause"),
      );
      newList.add(returnInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    wulhdReturnInvoiceDataList = newList;
    notifyListeners();
  }

  List<ReturnInvoice> get getWulhdReturnInvoiceDataList {
    return wulhdReturnInvoiceDataList;
  }

  Future<void> addWulhdReturnInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdReturnInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdReturnInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getWulhdReturnInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getUnitPrice() {
    return wulhdReturnInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.unitPrice ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKdvRat() {
    return wulhdReturnInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getAmountWithKDV() {
    return wulhdReturnInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateWulhdReturnInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdReturnInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdReturnInvoiceDB')
            .where('returnNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getWulhdReturnInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteWulhdReturnInvoice(String returnNo) async {
    try {
      if (!canDeleteWulhdReturnInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdReturnInvoiceDB')
            .where('returnNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getWulhdReturnInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
