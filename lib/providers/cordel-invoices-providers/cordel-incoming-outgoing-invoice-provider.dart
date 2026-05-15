import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/invoice-category.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class CordelIncomingOutgoingInvoiceProvider with ChangeNotifier {
  List<InvoiceCategory> categoryDataList = [];

  getCordelIncomingInvoiceData() async {

    List<InvoiceCategory> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelIncomingOutgoingInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      InvoiceCategory invoicePaymentCategory = InvoiceCategory( 
        id: element.get("id"),
        incomingOutgoingInvoice: element.get("incomingOutgoingInvoice"),
      );
      newList.add(invoicePaymentCategory);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.incomingOutgoingInvoice!.compareTo(b.incomingOutgoingInvoice!));

    categoryDataList = newList;
    notifyListeners();
  }

  List<InvoiceCategory> get getCordelIncomingInvoiceDataList {
    return categoryDataList;
  }

  Future<void> addCordelIncomingInvoice(Map<String, dynamic> data) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelIncomingOutgoingInvoiceDB').doc();
        transaction.set(newRef, data);

        // Refresh the data after adding
        await getCordelIncomingInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateCordelIncomingInvoice({
    required String materialCode,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelIncomingOutgoingInvoiceDB')
            .where('id', isEqualTo: materialCode)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }
        await getCordelIncomingInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteCordelIncomingInvoice(String id) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelIncomingOutgoingInvoiceDB')
            .where('id', isEqualTo: id)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getCordelIncomingInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
