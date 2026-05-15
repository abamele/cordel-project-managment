import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/material-stock.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/role.dart';
import '../models/users.dart';

class MaterialStockProvider with ChangeNotifier {
  List<MaterialStock> materialStockDataList = [];
  Users? _currentUser;
  bool _isLoading = true;
  int _criticalMaterialsCount = 0;

  int get criticalMaterialsCount => _criticalMaterialsCount;
  // Public getter ekleyin
  Users? get currentUser => _currentUser;
  // Set the current user - DEĞİŞTİRİLDİ
  void setCurrentUser(Users user, {bool notify = false}) {
    if (_currentUser?.uuid != user.uuid) {
      _currentUser = user;
      if (notify) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });
      }
    }
  }
  // Check permission before performing operations
  bool get canViewStock => MaterialStock.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateStock => MaterialStock.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditStock => MaterialStock.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteStock => MaterialStock.canUserPerformAction(_currentUser, Perm.delete);

  getMaterialStockData() async {
    // Kullanıcı kontrolü - eğer kullanıcı yoksa exception atmak yerine çıkış yap
    //if (_currentUser == null) return;
    /*if (!canViewStock) {
      materialStockDataList = [];
      _isLoading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
      return;
    }*/

    //_isLoading = true;
    /*WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });*/
    List<MaterialStock> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("MaterialStockDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      MaterialStock materialStock = MaterialStock(
        materialCode: element.get("materialCode"),
        materilaName: element.get("materilaName"),
        model: element.get("model"),
        unit: element.get("unit"),
        stockQt: element.get("stockQt"),
        entryQt: element.get("entryQt"),
        outputQt: element.get("outputQt"),
        date: element.get("date"),
        //time: element.get("time"),
        location: element.get("location"),
        persResponsible: element.get("persResponsible"),
        comment: element.get("comment"),
        categoryName: element.get("categoryName"),
        criticalLevel: element.get("criticalLevel") ?? 50, // Default to 50 if not set
      );
      newList.add(materialStock);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    materialStockDataList = newList;
    // Kritik malzeme sayısını hesapla
    _calculateCriticalMaterialsCount();

    notifyListeners();
  }

  List<MaterialStock> get getMaterialStockDataList {
    return materialStockDataList;
  }

  // Kritik malzeme sayısını hesaplayan yardımcı metod
  void _calculateCriticalMaterialsCount() {
    _criticalMaterialsCount = materialStockDataList.where((material) {
      try {
        // Stock miktarını sayıya çevir (null veya boş string durumunda 0 kabul et)
        int stock = int.tryParse(material.stockQt?.toString() ?? '0') ?? 0;

        // Kritik seviyeyi al (null durumunda default 50)
        int criticalLevel = material.criticalLevel ?? 50;

        // Stok miktarı kritik seviyenin altında veya eşitse kritik kabul et
        return stock <= criticalLevel;
      } catch (e) {
        print('Error calculating critical level for material ${material.materialCode}: $e');
        return false;
      }
    }).length;
  }

  // method to get filtered data by category
  List<MaterialStock> getMaterialStockByCategory(String categoryName) {
    return materialStockDataList.where((item) =>
    item.categoryName == categoryName
    ).toList();
  }

  Future<void> addMaterialStock(Map<String, dynamic> data) async {
    try {
      if (!canCreateStock) {
        throw Exception('User does not have permission to create stock');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('MaterialStockDB').doc();
        transaction.set(newRef, data);

        // Refresh the data after adding
        await getMaterialStockData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateMaterialStock({
    required String materialCode,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditStock) {
        throw Exception('User does not have permission to edit stock');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('MaterialStockDB')
            .where('materialCode', isEqualTo: materialCode)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getMaterialStockData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteMaterialStock(String materialCode) async {
      try {
        if (!canDeleteStock) {
          throw Exception('User does not have permission to delete stock');
        }
        await FirebaseFirestore.instance.runTransaction((transaction) async {
          // First find the document with matching id within the transaction
          final querySnapshot = await FirebaseFirestore.instance
              .collection('MaterialStockDB')
              .where('materialCode', isEqualTo: materialCode)
              .get();

          // Delete all matching documents within the transaction
          for (final doc in querySnapshot.docs) {
            transaction.delete(doc.reference);
          }

          // Refresh the data after deleting
          await getMaterialStockData();
        });
      } on FirebaseAuthException catch (e) {
        print('Hata: ${e.message}');
      }
  }
}
