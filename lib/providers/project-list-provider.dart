// project-provider.dart
import 'package:cordelprojectmanagement/screens/projects/project-list-model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/role.dart';
import '../models/users.dart';

class ProjectListProvider with ChangeNotifier {
  bool isDataLoaded = false;
  List<ProjectListModel> _projectDataList = [];
  List<ProjectListModel> _topProjects = [];
  Users? _currentUser;
  bool _isLoading = true;
  List<ProjectListModel> get getProjectDataList => _projectDataList;
  int _activeProjectCount = 0;
  int _completedProjectsCount = 0;

  int get activeProjectCount => _activeProjectCount;
  int get completedProjectsCount => _completedProjectsCount;
  List<ProjectListModel> get topProjects => _topProjects;

  int get projectCount => _projectDataList.length;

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
  bool get canViewProject => ProjectListModel.canUserPerformAction(_currentUser, Perm.view);
  bool get canCreateProject => ProjectListModel.canUserPerformAction(_currentUser, Perm.create);
  bool get canEditProject => ProjectListModel.canUserPerformAction(_currentUser, Perm.edit);
  bool get canDeleteProject => ProjectListModel.canUserPerformAction(_currentUser, Perm.delete);

  Future<void> getProjectListData() async {
    try {
      // Kullanıcı kontrolü - eğer kullanıcı yoksa exception atmak yerine çıkış yap
      if (_currentUser == null) return;
      if (!canViewProject) {
        _projectDataList = [];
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

      List<ProjectListModel> newList = [];
      QuerySnapshot projectSnapshot = await FirebaseFirestore.instance
          .collection("ProjectsDB")
          .orderBy('projectCode')
          .get();

      projectSnapshot.docs.forEach((element) {
        ProjectListModel projectModel = ProjectListModel.fromMap(
          element.data() as Map<String, dynamic>,
          element.id,
        );
        newList.add(projectModel);
      });

      _projectDataList = newList;
      // Aktif ve tamamlanmış proje sayılarını hesapla
      _calculateProjectListCounts();
      _isLoading = false;
      isDataLoaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

    } catch (e) {
      print('Error fetching projects: $e');
      _isLoading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
      throw e;
    }
  }
  // Aktif ve tamamlanmış proje sayılarını hesaplayan yardımcı metod
  void _calculateProjectListCounts() {
    _activeProjectCount = _projectDataList
        .where((project) => project.projectState == "Devam Ediyor")
        .length;

    _completedProjectsCount = _projectDataList
        .where((project) => project.projectState == "Tamamlandı")
        .length;
  }

  Future<void> getTopProjectsList() async {
    // First get all projects
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection("ProjectsDB")
        .get();
    // Then filter and sort locally
    _topProjects = snapshot.docs
        .map((doc) => ProjectListModel(
      projectCode: doc.get("projectCode"),
      projectName: doc.get("projectName"),
      location: doc.get("location"),
      customerName: doc.get("customerName"),
      constructionDate: doc.get("constructionDate"),
      installedCapacity: doc.get("installedCapacity"),
      projectManager: doc.get("projectManager"),
      projectState: doc.get("projectState"),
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


  Future<void> addProjectList(Map<String, dynamic> data) async {
    try {
      if (!canCreateProject) {
        throw Exception('User does not have permission to create ');
      }
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final newRef= FirebaseFirestore.instance
            .collection('ProjectsDB').doc();
        transaction.set(newRef, data);

        // Refresh the data after adding
        await getProjectListData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> updateProjectList({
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

        await getProjectListData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  Future<void> deleteProjectList(String projectId) async {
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
        await getProjectListData(); // Refresh data
      });
    } on FirebaseAuthException catch (e) {
      print('Hata: ${e.message}');
    }
  }

  // Search functionality
  List<ProjectListModel> searchProjects(String query) {
    if (query.isEmpty) return _projectDataList;

    return _projectDataList.where((project) {
      return project.projectCode.toLowerCase().contains(query.toLowerCase()) ||
          project.projectName.toLowerCase().contains(query.toLowerCase()) ||
          project.customerName.toLowerCase().contains(query.toLowerCase()) ||
          project.projectManager.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }
}