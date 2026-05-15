import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/activity.dart';

class ActivityProvider with ChangeNotifier {
  List<Activity> _activities = [];

  List<Activity> get activities => _getSortedActivities();

  // Tarih ve zamana göre sıralanmış aktiviteler (yeniden eskiye)
  List<Activity> _getSortedActivities() {
    return _activities..sort((a, b) => b.date.compareTo(a.date));
  }

  // İlk 5 aktivite (en yeni)
  List<Activity> get latestActivities {
    final sorted = _getSortedActivities();
    return sorted.take(4).toList();
  }

  // Firebase'den aktiviteleri çekme
  getActivityData() async {
    List<Activity> newList = [];

    try {
      QuerySnapshot activitySnapshot = await FirebaseFirestore.instance
          .collection("ActivityDB")
          .orderBy('date', descending: true) // Firebase'de de sırala
          .get();

      for (var element in activitySnapshot.docs) {
        Activity activity = Activity(
          id: element.get("id"),
          type: element.get("type"),
          title: element.get("title"),
          description: element.get("description"),
          date: element.get("date").toDate(),
          user: element.get("user"),
          color: element.get("color"),
        );
        newList.add(activity);
      }

      _activities = newList;
      notifyListeners();

    } catch (error) {
      if (kDebugMode) {
        print("Aktivite verileri çekilirken hata oluştu: $error");
      }
    }
  }

  // Yeni aktivite ekleme
  addActivity(Activity activity) async {
    try {
      // Firebase'e ekle
      DocumentReference docRef = await FirebaseFirestore.instance
          .collection("ActivityDB")
          .add({
        'id': activity.id,
        'type': activity.type,
        'title': activity.title,
        'description': activity.description,
        'date': Timestamp.fromDate(activity.date),
        'user': activity.user,
        'color': activity.color,
      });

      // Lokal listeye ekle (ID'yi güncelle)
      activity.id = docRef.id;
      _activities.add(activity);

      notifyListeners();

    } catch (error) {
      if (kDebugMode) {
        print("Aktivite eklenirken hata oluştu: $error");
      }
      rethrow;
    }
  }

}
