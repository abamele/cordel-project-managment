import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/proforma-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class CordelProformaInvoiceProvider with ChangeNotifier {
  List<ProformaInvoice> proformaInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewCordelProformaInvoice => ProformaInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateCordelProformaInvoice => ProformaInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditCordelProformaInvoice => ProformaInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteCordelProformaInvoice => ProformaInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getProformaInvoiceData() async {
    List<ProformaInvoice> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelProformaInvoiceDB")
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

    proformaInvoiceDataList = newList;
    notifyListeners();
  }

  List<ProformaInvoice> get getProformaInvoiceDataList {
    return proformaInvoiceDataList;
  }

  Future<void> addProformaInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateCordelProformaInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelProformaInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getProformaInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getUnitPrice() {
    return proformaInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.unitPrice ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKdvRat() {
    return proformaInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getAmountWithKDV() {
    return proformaInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateProformaInvoice({
    required String proformaNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditCordelProformaInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelProformaInvoiceDB')
            .where('proformaNo', isEqualTo: proformaNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getProformaInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteProformaInvoice(String proformaNo) async {
    try {
      if (!canDeleteCordelProformaInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelProformaInvoiceDB')
            .where('proformaNo', isEqualTo: proformaNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getProformaInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
