import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/collection-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class WulhdCollectionInvoiceProvider with ChangeNotifier {
  List<CollectionInvoice> wulhdCollectionInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdCollectionInvoice => CollectionInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdCollectionInvoice => CollectionInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdCollectionInvoice => CollectionInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdCollectionInvoice => CollectionInvoice.canUserPerformAction(_currentUser, Perm.delete);
  getWulhdCollectionInvoiceData() async {

    List<CollectionInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdCollectionInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      CollectionInvoice collectionInvoice = CollectionInvoice(
        collectionNo: element.get("collectionNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        customerName: element.get("customerName"),
        invoiceNo: element.get("invoiceNo"),
        amount: element.get("amount"),
        remainingBalance: element.get("remainingBalance"),
        methodOfPayment: element.get("methodOfPayment"),
        //doviz: element.get("doviz"),
        persResponsible: element.get("persResponsible"),
        comment: element.get("comment"),
      );
      newList.add(collectionInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    wulhdCollectionInvoiceDataList = newList;
    notifyListeners();
  }

  List<CollectionInvoice> get getWulhdCollectionInvoiceDataList {
    return wulhdCollectionInvoiceDataList;
  }

  Future<void> addWulhdCollectionInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdCollectionInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdCollectionInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getWulhdCollectionInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getRemainingBalance() {
    return wulhdCollectionInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.remainingBalance ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getAmount() {
    return wulhdCollectionInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amount ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateWulhdCollectionInvoice({
    required String collectionNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdCollectionInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdCollectionInvoiceDB')
            .where('collectionNo', isEqualTo: collectionNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getWulhdCollectionInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteWulhdCollectionInvoice(String collectionNo) async {
    try {
      if (!canDeleteWulhdCollectionInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdCollectionInvoiceDB')
            .where('collectionNo', isEqualTo: collectionNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getWulhdCollectionInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

}
