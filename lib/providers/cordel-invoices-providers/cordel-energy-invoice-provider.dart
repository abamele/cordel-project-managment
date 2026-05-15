import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/abone-invoice.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/energy.dart';
import '../../models/maintenance-service-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class CordelEnergyInvoiceProvider with ChangeNotifier {
  List<EnergyInvoice> energyInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewCordelEnergyInvoice => EnergyInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateCordelEnergyInvoice => EnergyInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditCordelEnergyInvoice => EnergyInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteCordelEnergyInvoice => EnergyInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getEnergyInvoiceData() async {

    List<EnergyInvoice> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelEnergyInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      EnergyInvoice energyInvoice = EnergyInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        energyCompanyName: element.get("energyCompanyName"),
        season: element.get("season"),
        energyType: element.get("energyType"),
        consuptionQuantity: element.get("consuptionQuantity"),
        unitPrice: element.get("unitPrice"),
        kdvRat: element.get("kdvRat"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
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
      if (!canCreateCordelEnergyInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelEnergyInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getEnergyInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }

  }

  Map<String, num> calculateTotals(List<EnergyInvoice> data) {
    num araToplam = 0;
    num toplamKDV = 0;
    num genelToplam = 0;

    for (var invoice in data) {
      if (invoice.state != "İade Edildi" &&
          invoice.state != "İptal Edildi" &&
          invoice.state != "Ödenmedi" &&
          invoice.state != "Gecikmiş" &&
          invoice.state != "Beklemede") {

        num unit = invoice.consuptionQuantity ?? 0;
        num unitPrice = invoice.unitPrice ?? 0;
        num kdvRat = invoice.kdvRat ?? 0;

        num amountWithoutKDV = unit * unitPrice;
        num kdvTutari = amountWithoutKDV * (kdvRat / 100);
        num amountWithKDV = amountWithoutKDV + kdvTutari;

        araToplam += amountWithoutKDV;
        toplamKDV += kdvTutari;
        genelToplam += amountWithKDV;
      }
    }

    return {
      'araToplam': araToplam,
      'toplamKDV': toplamKDV,
      'genelToplam': genelToplam,
    };
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateEnergyInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditCordelEnergyInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelEnergyInvoiceDB')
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
      if (!canDeleteCordelEnergyInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelEnergyInvoiceDB')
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
