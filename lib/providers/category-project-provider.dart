import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/category-project.dart';

class CategoryProjectProvider with ChangeNotifier {
  List<CategoryProject> categoryDataList = [];

  getCategoryProjectData() async {
    List<CategoryProject> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("CategoryProjectDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      CategoryProject categoryProject = CategoryProject(
        id: element.get("id"),
        categoryName: element.get("categoryName"),
      );
      newList.add(categoryProject);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.categoryName!.compareTo(b.categoryName!));

    categoryDataList = newList;
    notifyListeners();
  }

  List<CategoryProject> get getCategoryProjectDataList {
    return categoryDataList;
  }

  Future<void> addCategoryProject(Map<String, dynamic> data) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
          final newRef= FirebaseFirestore.instance
            .collection('CategoryProjectDB').doc();
            transaction.set(newRef, data);

        // Refresh the data after adding
        await getCategoryProjectData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

// UPDATE: Modify an existing category project
  Future<void> updateCategoryProject({
    required String materialCode,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('CategoryProjectDB')
            .where('id', isEqualTo: materialCode)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getCategoryProjectData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteCategoryProject(String id) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('CategoryProjectDB')
            .where('id', isEqualTo: id)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getCategoryProjectData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }
}
