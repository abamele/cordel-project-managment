import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/abone-invoice.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/energy.dart';
import '../../models/maintenance-service-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class WulhdEnergyInvoiceProvider with ChangeNotifier {
  List<EnergyInvoice> energyInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewWulhdEnergyInvoice => EnergyInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateWulhdEnergyInvoice => EnergyInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditWulhdEnergyInvoice => EnergyInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteWulhdEnergyInvoice => EnergyInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getEnergyInvoiceData() async {

    List<EnergyInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("WulhdEnergyInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      EnergyInvoice energyInvoice = EnergyInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        energyCompanyName: element.get("energyCompanyName"),
        energyType: element.get("energyType"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        pdfFile: element.get("imageFile"),
        comment: element.get("comment"),
      );
      newList.add(energyInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    energyInvoiceDataList = newList;
    notifyListeners();
  }

  List<EnergyInvoice> get getEnergyInvoiceDataList {
    return energyInvoiceDataList;
  }

  Future<void> addEnergyInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateWulhdEnergyInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('WulhdEnergyInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getEnergyInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }

  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return energyInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKDVRat() {
    return energyInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getTotalAmountWithKDV() {
    return energyInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateEnergyInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditWulhdEnergyInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdEnergyInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getEnergyInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteEnergyInvoice(String returnNo) async {
    try {
      if (!canDeleteWulhdEnergyInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('WulhdEnergyInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getEnergyInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
