import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/abone-invoice.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/role.dart';
import '../../models/users.dart';

class WulhdAboneInvoiceProvider with ChangeNotifier {
  List<AboneInvoice> aboneDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdAboneInvoice => AboneInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdAboneInvoice => AboneInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdAboneInvoice => AboneInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdAboneInvoice => AboneInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getAboneInvoiceData() async {

    List<AboneInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdAboneInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      AboneInvoice aboneInvoice = AboneInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        companyName: element.get("companyName"),
        serviceType: element.get("serviceType"),
        season: element.get("season"),
        unit: element.get("unit"),
        unitPrice: element.get("unitPrice"),
        kdvRat: element.get("kdvRat"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        comment: element.get("comment"),
      );
      newList.add(aboneInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    aboneDataList = newList;
    notifyListeners();
  }

  List<AboneInvoice> get getAboneInvoiceDataList {
    return aboneDataList;
  }

  Future<void> addAboneInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdAboneInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdAboneInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getAboneInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return aboneDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKDVRat() {
    return aboneDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getTotalAmountWithKDV() {
    return aboneDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateAboneInvoice({
    required String invoiceNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdAboneInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdAboneInvoiceDB')
            .where('invoiceNo', isEqualTo: invoiceNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getAboneInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteAboneInvoice(String invoiceNo) async {
    try {
      if (!canDeleteWulhdAboneInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdAboneInvoiceDB')
            .where('invoiceNo', isEqualTo: invoiceNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getAboneInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
