import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/role.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/stock-category.dart';
import '../models/users.dart';

class MaterialStockTrackingProvider with ChangeNotifier {
  List<StockCategory> categoryDataList = [];
  Users? _currentUser;
  bool _isLoading= false;
  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewInvoice => StockCategory.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateInvoice => StockCategory.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditInvoice => StockCategory.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteInvoice => StockCategory.canUserPerformAction(_currentUser, Perm.delete);

  getMaterialStockTrackingData() async {
    // Kullanıcı kontrolü - eğer kullanıcı yoksa exception atmak yerine çıkış yap
    if (_currentUser == null) return;
    if (!canViewInvoice) {
      categoryDataList = [];
      _isLoading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
      return;
    }
    _isLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
    List<StockCategory> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("MaterialStockTrackingDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      StockCategory stockCategory = StockCategory(
        id: element.get("id"),
        categoryName: element.get("stockName"),
      );
      newList.add(stockCategory);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.categoryName!.compareTo(b.categoryName!));

    categoryDataList = newList;
    notifyListeners();
  }

  List<StockCategory> get getMaterialStockTrackingDataList {
    return categoryDataList;
  }

  Future<void> addMaterialStockTracking(Map<String, dynamic> data) async {
    try {
      if (!canCreateInvoice) {
        throw Exception('User does not have permission to create');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('MaterialStockTrackingDB').doc();
        transaction.set(newRef, data);

        // Refresh the data after adding
        await getMaterialStockTrackingData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateInvoicePaymentt({
    required String id,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditInvoice) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('MaterialStockTrackingDB')
            .where('id', isEqualTo: id)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getMaterialStockTrackingData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteInvoicePayment(String id) async {
    try {
      if (!canDeleteInvoice) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('MaterialStockTrackingDB')
            .where('id', isEqualTo: id)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getMaterialStockTrackingData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
