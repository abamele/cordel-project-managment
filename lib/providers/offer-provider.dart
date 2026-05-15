import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/offer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/role.dart';
import '../models/users.dart';

class OfferProvider with ChangeNotifier {
  List<Offer> offerDataList = [];
  int _pendingOffersCount = 0;
  Users? _currentUser;

  int get pendingOffersCount => _pendingOffersCount;

  // Set the current user
  void setCurrentUser(Users user) {
    _currentUser = user;
  }

  // Check permission before performing operations
  bool get canViewOffers => Offer.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateOffers => Offer.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditOffers => Offer.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteOffers => Offer.canUserPerformAction(_currentUser, Perm.delete);


  getOfferData() async {
    if (!canViewOffers) {
      print('User does not have permission to view offers');
      return;
    }
    List<Offer> newList = [];
    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("OfferDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      Offer offer = Offer(
        id: element.get("id"),
        offerDate: element.get("offerDate"),
        companyName: element.get("companyName"),
        referanceName: element.get("referanceName"),
        dc: element.get("dc"),
        customerName: element.get("customerName"),
        location: element.get("location"),
        /*serviceName: element.get("serviceName"),
        unitPrice: element.get("unitPrice"),
        quantity: element.get("quantity"),
        kdvRat: element.get("kdvRat"),
        amountWithoutKDV: element.get("amountWithoutKDV"),
        amountWithKDV: element.get("amountWithKDV"),*/
        offerState: element.get("offerState"),
        comment: element.get("comment"),
      );
      newList.add(offer);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.offerDate!.compareTo(b.offerDate!));

    offerDataList = newList;
    // Bekleyen teklif sayısını hesapla
    _calculatePendingOffersCount();
    notifyListeners();
  }

  List<Offer> get getOfferDataList {
    return offerDataList;
  }

  // Bekleyen teklif sayısını hesaplayan yardımcı metod
  void _calculatePendingOffersCount() {
    _pendingOffersCount = offerDataList
        .where((offer) => offer.offerState == 'Beklemede')
        .length;
  }

  Future<void> addOffer(Map<String, dynamic> data) async {
    if (!canCreateOffers) {
      throw Exception('User does not have permission to create offers');
    }
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('OfferDB').doc();
        transaction.set(newRef, data);

        // Refresh the data after adding
        await getOfferData();
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Method to calculate the sum of unit prices
  /*double getAmountWithoutKDV() {
    return offerDataList.fold(0, (sum, data) {
      return sum + (data.amountWithoutKDV ?? 0);
    });
  }

  // Method to calculate the sum of quantities
  double getKdvRat() {
    return offerDataList.fold(0, (sum, data) {
      return sum + (data.kdvRat ?? 0);
    });
  }

  // Method to calculate the sum of amounts with VAT
  double getAmountWithKDV() {
    return offerDataList.fold(0, (sum, data) {
      return sum + (data.amountWithKDV ?? 0);
    });
  }*/

  // UPDATE: Modify an existing return invoice
  Future<void> updateOffer({
    required String id,
    required Map<String, dynamic> updatedData,
  }) async {
    if (!canEditOffers) {
      throw Exception('User does not have permission to edit offers');
    }
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('OfferDB')
            .where('id', isEqualTo: id)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getOfferData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteOffer(String id) async {
      try {
        if (!canDeleteOffers) {
          throw Exception('User does not have permission to delete offers');
        }
        await FirebaseFirestore.instance.runTransaction((transaction) async {
          // First find the document with matching id within the transaction
          final querySnapshot = await FirebaseFirestore.instance
              .collection('OfferDB')
              .where('id', isEqualTo: id)
              .get();

          // Delete all matching documents within the transaction
          for (final doc in querySnapshot.docs) {
            transaction.delete(doc.reference);
          }

          // Refresh the data after deleting
          await getOfferData();
        });
      } on FirebaseAuthException catch (e) {
        print('Hata: ${e.message}');
      }
  }
}
