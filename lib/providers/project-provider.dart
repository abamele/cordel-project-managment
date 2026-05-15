import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/project.dart';
import '../models/role.dart';
import '../models/users.dart';

class ProjectProvider with ChangeNotifier {
  List<ProjectModel> projectDataList = [];
  List<ProjectModel> _topProjects = [];
  Users? _currentUser;
  int _activeProjectCount = 0;
  int _completedProjectsCount = 0;
  bool _isLoading = true;
  int get activeProjectCount => _activeProjectCount;
  int get completedProjectsCount => _completedProjectsCount;
  List<ProjectModel> get topProjects => _topProjects;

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
  bool get canViewProject => ProjectModel.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateProject => ProjectModel.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditProject => ProjectModel.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteProject => ProjectModel.canUserPerformAction(_currentUser, Perm.delete);

  getProjectData() async {
    // Kullanıcı kontrolü - eğer kullanıcı yoksa exception atmak yerine çıkış yap
    if (_currentUser == null) return;
    if (!canViewProject) {
      projectDataList = [];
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

    List<ProjectModel> newList = [];
    QuerySnapshot reviewServiceValue =
        await FirebaseFirestore.instance.collection("ProjectsDB").get();
    reviewServiceValue.docs.forEach((element) {
      ProjectModel project = ProjectModel(
        projectCode: element.get("projectCode"),
        projectName: element.get("projectName"),
        customerName: element.get("customerName"),
        constructionDate: element.get("constructionDate"),
        installedCapacity: element.get("installedCapacity"),
        location: element.get("location"),
        projectManager: element.get("projectManager"),
        projectState: element.get("projectState"),
        notes: element.get("notes"),
        projectDesignFile: element.get("projectDesignFile"),
        licenseFile: element.get("licenseFile"),
        acceptanceFile: element.get("acceptanceFile"),

      );
      newList.add(project);
    });

    // Sort the list by categoryName
    newList.sort((a, b) => a.constructionDate.compareTo(b.constructionDate));

    projectDataList = newList;
    // Add logic to count pending offers
    _activeProjectCount = projectDataList
        .where((project) => project.projectState == 'Devam Ediyor')
        .length;
    _completedProjectsCount = projectDataList
        .where((project) => project.projectState == 'Tamamlandı')
        .length;
    notifyListeners();
  }

  List<ProjectModel> get getProjectDataList {
    return projectDataList;
  }

  Future<void> getTopProjects() async {
    // First get all projects
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection("ProjectsDB")
        .get();

    // Then filter and sort locally
    _topProjects = snapshot.docs
        .map((doc) => ProjectModel(
      projectCode: doc.get("projectCode"),
      projectName: doc.get("projectName"),
      customerName: doc.get("customerName"),
      constructionDate: doc.get("constructionDate"),
      installedCapacity: doc.get("installedCapacity"),
      projectState: doc.get("projectState"),
      location: doc.get("location"),
      projectManager: doc.get("projectManager"),
      licenseFile: doc.get("licenseFile"),
      projectDesignFile: doc.get("projectDesignFile"),
      acceptanceFile: doc.get("acceptanceFile"),
      notes: doc.get("notes"),
    ))
        .where((project) =>
    project.projectState == "Devam Ediyor" ||
        project.projectState == "Tamamlandı")
        .toList()
      ..sort((a, b) => b.constructionDate.compareTo(a.constructionDate)); // Newest first

    // Take only top 10
    if (_topProjects.length > 10) {
      _topProjects = _topProjects.sublist(0, 10);
    }

    notifyListeners();
  }

  Future<void> addProject(Map<String, dynamic> data) async {
    try {
      if (!canCreateProject) {
        throw Exception('User does not have permission to create ');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('ProjectsDB').doc();
        transaction.set(newRef, data);

        // Refresh the data after adding
        await getProjectData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> updateProject({
    required String projectId,
    required Map<String, dynamic> updatedData,
  }) async {
    try {
      if (!canEditProject) {
        throw Exception('User does not have permission to edit');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('ProjectsDB')
            .where('projectCode', isEqualTo: projectId)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          for (DocumentSnapshot doc in querySnapshot.docs) {
            // Use transaction.update instead of batch within transaction
            transaction.update(doc.reference, updatedData);
          }
        }

        await getProjectData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteProject(String projectId) async {
    try {
      if (!canDeleteProject) {
        throw Exception('User does not have permission to delete');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // First find the document with matching id within the transaction
        final querySnapshot = await FirebaseFirestore.instance
            .collection('ProjectsDB')
            .where('projectCode', isEqualTo: projectId)
            .get();

        // Delete all matching documents within the transaction
        for (final doc in querySnapshot.docs) {
          transaction.delete(doc.reference);
        }

        // Refresh the data after deleting
        await getProjectData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Search functionality
  List<ProjectModel> searchProjects(String query) {
    if (query.isEmpty) return projectDataList;

    return projectDataList.where((project) {
      return project.projectCode.toLowerCase().contains(query.toLowerCase()) ||
          project.projectName.toLowerCase().contains(query.toLowerCase()) ||
          project.customerName.toLowerCase().contains(query.toLowerCase()) ||
          project.projectManager.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }
}
