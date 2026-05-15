import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/invoice-category.dart';
import '../models/role.dart';
import '../models/users.dart';

class InvoicePaymentProvider with ChangeNotifier {
  List<InvoiceCategory> categoryDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewIncoice => InvoiceCategory.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateIncoice => InvoiceCategory.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditIncoice => InvoiceCategory.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteIncoice => InvoiceCategory.canUserPerformAction(_currentUser, Perm.delete);

  getInvoicePaymentData() async {
    if (!canViewIncoice) {
      throw Exception('User does not have permission to view');
    }
    List<InvoiceCategory> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("InvoicePaymentCategoriesDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      InvoiceCategory invoicePaymentCategory = InvoiceCategory(
        id: element.get("id"),
        categoryName: element.get("companyName"),
        incomingOutgoingInvoice: element.get("incomingOutgoingInvoice"),
      );
      newList.add(invoicePaymentCategory);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.categoryName!.compareTo(b.categoryName!));

    categoryDataList = newList;
    notifyListeners();
  }

  List<InvoiceCategory> get getInvoicePaymentDataList {
    return categoryDataList;
  }

  Future<void> addInvoicePayment(Map<String, dynamic> data) async {
    try {
      if (!canCreateIncoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('InvoicePaymentCategoriesDB').doc();
        transaction.set(newRef, data);

        // Refresh the data after adding
        await getInvoicePaymentData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateInvoicePaymentt({
    required String materialCode,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditIncoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('InvoicePaymentCategoriesDB')
            .where('id', isEqualTo: materialCode)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }
        await getInvoicePaymentData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteInvoicePayment(String id) async {
    try {
      if (!canDeleteIncoice) {
        throw Exception('User does not have permission to delete ');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('InvoicePaymentCategoriesDB')
            .where('id', isEqualTo: id)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getInvoicePaymentData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
