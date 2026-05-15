import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/return-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class CordelReturnInvoiceProvider with ChangeNotifier {
  List<ReturnInvoice> returnInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewCordelReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateCordelReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditCordelReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteCordelReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getReturnInvoiceData() async {
    List<ReturnInvoice> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelReturnInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      ReturnInvoice returnInvoice = ReturnInvoice(
        //returnInvoiceID: element.get("returnInvoiceID"),
        returnNo: element.get("returnNo"),
        date: element.get("date"),
        companyName: element.get("companyName"),
        invoiceNo: element.get("invoiceNo"),
        materialName: element.get("materialName"),
        quantity: element.get("quantity"),
        unitPrice: element.get("unitPrice"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        //methodOfPayment: element.get("methodOfPayment"),
        returnCause: element.get("returnCause"),
      );
      newList.add(returnInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    returnInvoiceDataList = newList;
    notifyListeners();
  }

  List<ReturnInvoice> get getReturnInvoiceDataList {
    return returnInvoiceDataList;
  }

  Map<String, num> calculateTotals(List<ReturnInvoice> data) {
    num araToplam = 0;
    num toplamKDV = 0;
    num genelToplam = 0;

    for (var invoice in data) {

        num unit = invoice.quantity ?? 0;
        num unitPrice = invoice.unitPrice ?? 0;
        num kdvRat = invoice.kdvRat ?? 0;

        num amountWithoutKDV = unit * unitPrice;
        num kdvTutari = amountWithoutKDV * (kdvRat / 100);
        num amountWithKDV = amountWithoutKDV + kdvTutari;

        araToplam += amountWithoutKDV;
        toplamKDV += kdvTutari;
        genelToplam += amountWithKDV;

    }

    return {
      'araToplam': araToplam,
      'toplamKDV': toplamKDV,
      'genelToplam': genelToplam,
    };
  }

  Future<void> addReturnInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateCordelReturnInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelReturnInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getReturnInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getUnitPrice() {
    return returnInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.unitPrice ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKdvRat() {
    return returnInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getAmountWithKDV() {
    return returnInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateReturnInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditCordelReturnInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelReturnInvoiceDB')
            .where('returnNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }
        await getReturnInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteReturnInvoice(String returnNo) async {
    try {
      if (!canDeleteCordelReturnInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelReturnInvoiceDB')
            .where('returnNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getReturnInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
