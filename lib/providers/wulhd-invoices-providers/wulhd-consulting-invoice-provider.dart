import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/consulting-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class WulhdConsultingInvoiceProvider with ChangeNotifier {
  List<ConsultingInvoice> consultingInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdConsultingInvoice => ConsultingInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdConsultingInvoice => ConsultingInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdConsultingInvoice => ConsultingInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdConsultingInvoice => ConsultingInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getConsultingInvoiceData() async {

    List<ConsultingInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdConsultingInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      ConsultingInvoice consultingInvoice = ConsultingInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        customerName: element.get("customerName"),
        consultingType: element.get("consultingType"),
        unitPrice: element.get("unitPrice"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        paymentState: element.get("paymentState"),
        pdfFile: element.get("imageFile"),
        comment: element.get("comment"),
      );
      newList.add(consultingInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    consultingInvoiceDataList = newList;
    notifyListeners();
  }

  List<ConsultingInvoice> get getConsultingInvoiceDataList {
    return consultingInvoiceDataList;
  }

  Future<void> addConsultingInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdConsultingInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdConsultingInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getConsultingInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }

  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return consultingInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKDVRat() {
    return consultingInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getTotalAmountWithKDV() {
    return consultingInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateConsultingInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdConsultingInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdConsultingInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getConsultingInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteConsultingInvoice(String returnNo) async {
    try {
      if (!canDeleteWulhdConsultingInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdConsultingInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getConsultingInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
