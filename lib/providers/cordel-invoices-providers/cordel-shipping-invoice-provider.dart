import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/abone-invoice.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../../models/maintenance-service-invoice.dart';
import '../../models/material-invoice.dart';
import '../../models/role.dart';
import '../../models/shipping-invoice.dart';
import '../../models/users.dart';

class CordelShippingInvoiceProvider with ChangeNotifier {
  List<ShippingInvoice> shippingInvoiceDataList = [];
  Users? _currentUser;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewCordelShippingInvoice => ShippingInvoice.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateCordelShippingInvoice => ShippingInvoice.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditCordelShippingInvoice => ShippingInvoice.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteCordelShippingInvoice => ShippingInvoice.canUserPerformAction(_currentUser, Perm.delete);

  getShippingInvoiceData() async {

    List<ShippingInvoice> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CordelShippingInvoiceDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      ShippingInvoice shippingInvoice = ShippingInvoice(
        invoiceNo: element.get("invoiceNo"),
        date: element.get("date"),
        //createdAt: element.get("createdAt"),
        companyName: element.get("companyName"),
        productDetail: element.get("productDetail"),
        shippingNo: element.get("shippingNo"),
        shippingType: element.get("shippingType"),
        vehicleType: element.get("vehicleType"),
        quantity: element.get("quantity"),
        unitPrice: element.get("unitPrice"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        kdvRat: element.get("kdvRat"),
        amountWithKDV: element.get("amountWithKDV"),
        methodOfPayment: element.get("methodOfPayment"),
        state: element.get("state"),
        pdfFile: element.get("imageFile"),
        comment: element.get("comment"),
      );
      newList.add(shippingInvoice);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    shippingInvoiceDataList = newList;
    notifyListeners();
  }

  List<ShippingInvoice> get getShippingInvoiceDataList {
    return shippingInvoiceDataList;
  }

  Map<String, num> calculateTotals(List<ShippingInvoice> data) {
    num araToplam = 0;
    num toplamKDV = 0;
    num genelToplam = 0;

    for (var invoice in data) {
      if (invoice.state != "İade Edildi" &&
          invoice.state != "İptal Edildi" &&
          invoice.state != "Ödenmedi" &&
          invoice.state != "Gecikmiş" &&
          invoice.state != "Beklemede") {

        num unit = invoice.quantity ?? 0;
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

  Future<void> addShippingInvoice(Map<String, dynamic> invoiceData) async {
    try {
      if (!canCreateCordelShippingInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('CordelShippingInvoiceDB').doc();
        transaction.set(newRef, invoiceData);

        // Refresh the data after adding
        await getShippingInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }

  }

  // Method to calculate the sum of unit prices
  double getAmountWithoutKDV() {
    return shippingInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKDVRat() {
    return shippingInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getTotalAmountWithKDV() {
    return shippingInvoiceDataList.fold(0, (sum, invoice) {
      return sum + (invoice.amountWithKDV ?? 0);
    });
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateShippingInvoice({
    required String returnNo,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditCordelShippingInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CordelShippingInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getShippingInvoiceData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteShippingInvoice(String returnNo) async {
    try {
      if (!canDeleteCordelShippingInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CordelShippingInvoiceDB')
            .where('invoiceNo', isEqualTo: returnNo)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getShippingInvoiceData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
