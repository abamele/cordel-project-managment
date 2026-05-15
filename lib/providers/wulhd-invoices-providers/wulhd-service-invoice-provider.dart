import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/role.dart';
import '../../models/service-invoice.dart';
import '../../models/users.dart';

class WulhdServiceInvoiceProvider with ChangeNotifier {
  List<ServiceInvoice> wulhdServiceInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdServiceInvoice => ServiceInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdServiceInvoice => ServiceInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdServiceInvoice => ServiceInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdServiceInvoice => ServiceInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getWulhdServiceInvoiceData() async {
    List<ServiceInvoice> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdServiceInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      ServiceInvoice serviceInvoice = ServiceInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        companyName: element.get("companyName"),
        serviceType: element.get("serviceType"),
        serviceDuration: element.get("serviceDuration"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        state: element.get("state"),
        comment: element.get("comment"),
      );
      newList.add(serviceInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    wulhdServiceInvoiceDataList = newList;
    notifyListeners();
  }

  List<ServiceInvoice> get getWulhdServiceInvoiceDataList {
    return wulhdServiceInvoiceDataList;
  }

  Future<void> addWulhdServiceInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdServiceInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdServiceInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getWulhdServiceInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return wulhdServiceInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKdvRat() {
    return wulhdServiceInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getAmountWithKDV() {
    return wulhdServiceInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateWulhdServiceInvoice({
    required String invoiceNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdServiceInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdServiceInvoiceDB')
            .where('invoiceNo', isEqualTo: invoiceNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getWulhdServiceInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteWulhdServiceInvoice(String invoiceNo) async {
    try {
      if (!canDeleteWulhdServiceInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdServiceInvoiceDB')
            .where('invoiceNo', isEqualTo: invoiceNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getWulhdServiceInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
