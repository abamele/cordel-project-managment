import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/invoice-category.dart';

class WulhdOutgoingInvoiceProvider with ChangeNotifier {
  List<InvoiceCategory> categoryDataList = [];

  getWulhdOutgoingInvoiceData() async {
    List<InvoiceCategory> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdOutgoingInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      InvoiceCategory invoicePaymentCategory = InvoiceCategory(
        id: element.get("id"),
        categoryName: element.get("categoryName"),
      );
      newList.add(invoicePaymentCategory);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.categoryName!.compareTo(b.categoryName!));

    categoryDataList = newList;
    notifyListeners();
  }

  List<InvoiceCategory> get getWulhdOutgoingDataList {
    return categoryDataList;
  }

  Future<void> addWulhdOutgoingInvoice(Map<String, dynamic> data) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdOutgoingInvoiceDB').doc();
        transaction.set(newRef, data);

        // Refresh the data after adding
        await getWulhdOutgoingInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateWulhdOutgoingInvoice({
    required String id,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdOutgoingInvoiceDB')
            .where('id', isEqualTo: id)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getWulhdOutgoingInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteWulhdOutgoingInvoice(String id) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdOutgoingInvoiceDB')
            .where('id', isEqualTo: id)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getWulhdOutgoingInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
