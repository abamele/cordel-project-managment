import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/rent-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class CordelOutgoingRentInvoiceProvider with ChangeNotifier {
  List<RentInvoice> rentInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewCordelOutgoingRentInvoice => RentInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateCordelOutgoingRentInvoice => RentInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditCordelOutgoingRentInvoice => RentInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteCordelOutgoingRentInvoice => RentInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getOutgoingRentInvoiceData() async {
    List<RentInvoice> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelOutgoingRentInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      RentInvoice rentInvoice = RentInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        place: element.get("place"),
        companyName: element.get("companyName"),
        season: element.get("season"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        comment: element.get("comment"),
      );
      newList.add(rentInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    rentInvoiceDataList = newList;
    notifyListeners();
  }

  List<RentInvoice> get getOutgoingRentInvoiceDataList {
    return rentInvoiceDataList;
  }

  Future<void> addRentInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateCordelOutgoingRentInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelOutgoingRentInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getOutgoingRentInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return rentInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKdvRat() {
    return rentInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getTotalAmountWithKDV() {
    return rentInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateRentInvoice({
    required String invoiceNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditCordelOutgoingRentInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelOutgoingRentInvoiceDB')
            .where('invoiceNo', isEqualTo: invoiceNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getOutgoingRentInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteRentInvoice(String invoiceNo) async {
    try {
      if (!canDeleteCordelOutgoingRentInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelOutgoingRentInvoiceDB')
            .where('invoiceNo', isEqualTo: invoiceNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getOutgoingRentInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
