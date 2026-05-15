import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/return-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class CordelOutgoingReturnInvoiceProvider with ChangeNotifier {
  List<ReturnInvoice> returnInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewCordelOutgoingReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateCordelOutgoingReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditCordelOutgoingReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteCordelOutgoingReturnInvoice => ReturnInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getOutgoingReturnInvoiceData() async {
    List<ReturnInvoice> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelOutgoingReturnInvoiceDB")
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
        returnCause: element.get("returnCause"),
      );
      newList.add(returnInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    returnInvoiceDataList = newList;
    notifyListeners();
  }

  List<ReturnInvoice> get getOutgoingReturnInvoiceDataList {
    return returnInvoiceDataList;
  }

  Future<void> addOutgoingReturnInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateCordelOutgoingReturnInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelOutgoingReturnInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getOutgoingReturnInvoiceData();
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
  Future<void> updateOutgoingReturnInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditCordelOutgoingReturnInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelOutgoingReturnInvoiceDB')
            .where('returnNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }
        await getOutgoingReturnInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteOutgoingReturnInvoice(String returnNo) async {
    try {
      if (!canDeleteCordelOutgoingReturnInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelOutgoingReturnInvoiceDB')
            .where('returnNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getOutgoingReturnInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
