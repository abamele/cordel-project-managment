import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/abone-invoice.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/maintenance-service-invoice.dart';
import '../../models/role.dart';
import '../../models/users.dart';

class CordelMaintenanceServiceInvoiceProvider with ChangeNotifier {
  List<MaintenanceServiceInvoice> maintenanceServiceInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewCordelMaintenanceServiceInvoice => MaintenanceServiceInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateCordelMaintenanceServiceInvoice => MaintenanceServiceInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditCordelMaintenanceServiceInvoice => MaintenanceServiceInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteCordelMaintenanceServiceInvoice => MaintenanceServiceInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getMaintenanceServiceInvoiceData() async {

    List<MaintenanceServiceInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelMaintenanceServiceInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      MaintenanceServiceInvoice maintenanceServiceInvoice = MaintenanceServiceInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        companyName: element.get("companyName"),
        serviceType: element.get("serviceType"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        unit: element.get("unit"),
        unitPrice: element.get("unitPrice"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        pdfFile: element.get("imageFile"),
        comment: element.get("comment"),
      );
      newList.add(maintenanceServiceInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    maintenanceServiceInvoiceDataList = newList;
    notifyListeners();
  }

  List<MaintenanceServiceInvoice> get getMaintenanceServiceInvoiceDataList {
    return maintenanceServiceInvoiceDataList;
  }

  Future<void> addMaintenanceServiceInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateCordelMaintenanceServiceInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelMaintenanceServiceInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getMaintenanceServiceInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }

  }

  Map<String, num> calculateTotals(List<MaintenanceServiceInvoice> data) {
    num araToplam = 0;
    num toplamKDV = 0;
    num genelToplam = 0;

    for (var invoice in data) {
      if (invoice.state != "İade Edildi" &&
          invoice.state != "İptal Edildi" &&
          invoice.state != "Ödenmedi" &&
          invoice.state != "Gecikmiş" &&
          invoice.state != "Beklemede") {

        num unit = invoice.unit ?? 0;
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
  Future<void> updateMaintenanceServiceInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditCordelMaintenanceServiceInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelMaintenanceServiceInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getMaintenanceServiceInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteMaintenanceServiceInvoice(String returnNo) async {
    try {
      if (!canDeleteCordelMaintenanceServiceInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelMaintenanceServiceInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getMaintenanceServiceInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
