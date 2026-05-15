import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/role.dart';
import '../../models/standart-sales-invoice.dart';
import '../../models/users.dart';

class CordelStandartSalesInvoiceProvider with ChangeNotifier {
  List<StandartSalesInvoice> standartSalesInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewCordelStandartSalesInvoice => StandartSalesInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateCordelStandartSalesInvoice => StandartSalesInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditCordelStandartSalesInvoice => StandartSalesInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteCordelStandartSalesInvoice => StandartSalesInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getStandartSalesInvoiceData() async {
    List<StandartSalesInvoice> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelStandartSalesInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      StandartSalesInvoice standartSalesInvoice = StandartSalesInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        customerName: element.get("customerName"),
        product: element.get("product"),
        unitPrice: element.get("unitPrice"),
        quantity: element.get("quantity"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        comment: element.get("comment"),
      );
      newList.add(standartSalesInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    standartSalesInvoiceDataList = newList;
    notifyListeners();
  }

  List<StandartSalesInvoice> get getStandartSalesInvoiceDataList {
    return standartSalesInvoiceDataList;
  }

  Future<void> addStandartSalesInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateCordelStandartSalesInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelStandartSalesInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getStandartSalesInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getUnitPrice() {
    return standartSalesInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.unitPrice ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKdvRat() {
    return standartSalesInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getAmountWithKDV() {
    return standartSalesInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateStandartSalesInvoice({
    required String invoiceNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditCordelStandartSalesInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelStandartSalesInvoiceDB')
            .where('invoiceNo', isEqualTo: invoiceNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getStandartSalesInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteStandartSalesInvoice(String invoiceNo) async {
    try {
      if (!canDeleteCordelStandartSalesInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelStandartSalesInvoiceDB')
            .where('invoiceNo', isEqualTo: invoiceNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getStandartSalesInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
