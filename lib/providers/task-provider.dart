import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cordelprojectmanagement/models/task.dart';
import 'package:flutter/cupertino.dart';

class TaskProvider with ChangeNotifier {
  List<TaskModel> taskModelDataList = [];

  int _todayTaskCount = 0;

  int get todayTaskCount => _todayTaskCount;

  getTaskData() async {
    List<TaskModel> newList = [];

    QuerySnapshot reviewServiceValue = await FirebaseFirestore.instance
        .collection("TaskDB")
        .get();
    reviewServiceValue.docs.forEach((element) {
      TaskModel taskModel = TaskModel(
        taskNo: element.get("taskNo"),
        taskName: element.get("taskName"),
        firstName: element.get("firstName"),
        lastName: element.get("lastName"),
        date: element.get("date"),
        taskState: element.get("taskState"),
        imageUrl: element.get("imageUrl"),
      );
      newList.add(taskModel);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.date!.compareTo(b.date!));

    taskModelDataList = newList;

    DateTime today = DateTime.now();
    // Format with leading zero for single-digit months/days
    String todayDate = "${today.day.toString().padLeft(2, '0')}/${today.month.toString().padLeft(2, '0')}/${today.year}";
    _todayTaskCount=taskModelDataList.where((task) => task.date == todayDate).length;
    notifyListeners();
  }

  List<TaskModel> get getTaskDataList {
    return taskModelDataList;
  }


  Future<void> addTask(Map<String, dynamic> data) async {
    try {
      await FirebaseFirestore.instance.collection('TaskDB').add(data);
      // Refresh the data after adding
      await getTaskData();
    } catch (e) {
      throw e;
    }
  }

  // UPDATE: Modify an existing return invoice
  Future<void> updateTask({
    required String productCode,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('TaskDB')
          .where('taskNo', isEqualTo: productCode)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        WriteBatch batch = FirebaseFirestore.instance.batch();
        for (DocumentSnapshot doc in querySnapshot.docs) {
          batch.update(doc.reference, updatedData);
        }
        await batch.commit();
      }

      await getTaskData(); // Refresh data
    } catch (e) {
      throw e;
    }
  }

  Future<void> deleteTask(String offerNo) async {
    try {
      // First find the document with matching returnNo
      final querySnapshot = await FirebaseFirestore.instance
          .collection('TaskDB')
          .where('taskNo', isEqualTo: offerNo)
          .get();

      // Delete all matching documents (there should ideally be only one)
      for (final doc in querySnapshot.docs) {
        await doc.reference.delete();
      }

      // Refresh the data after deleting
      await getTaskData();
    } catch (e) {
      throw e;
    }
  }
}
