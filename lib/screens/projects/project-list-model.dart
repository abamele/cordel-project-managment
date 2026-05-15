// project-model.dart
import '../../models/role.dart';
import '../../models/users.dart';

class ProjectListModel {
  final String projectCode;
  final String projectName;
  final String constructionDate;
  final String installedCapacity;
  final String location;
  final String projectState;
  final String customerName;
  final String projectManager;
  final String? projectDesignFile;
  final String? licenseFile;
  final String? acceptanceFile;
  final String notes;

  ProjectListModel({
    required this.projectCode,
    required this.projectName,
    required this.constructionDate,
    required this.installedCapacity,
    required this.location,
    required this.projectState,
    required this.customerName,
    required this.projectManager,
    this.projectDesignFile,
    this.licenseFile,
    this.acceptanceFile,
    required this.notes,
  });

  factory ProjectListModel.fromMap(Map<String, dynamic> data, String id) {
    return ProjectListModel(
      projectCode: data['projectCode'] ?? '',
      projectName: data['projectName'] ?? '',
      constructionDate: data['constructionDate'] ?? '',
      installedCapacity: data['installedCapacity'] ?? '',
      location: data['location'] ?? '',
      projectState: data['projectState'] ?? '',
      customerName: data['customerName'] ?? '',
      projectManager: data['projectManager'] ?? '',
      projectDesignFile: data['projectDesignFile'],
      licenseFile: data['licenseFile'],
      acceptanceFile: data['acceptanceFile'],
      notes: data['notes'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectCode': projectCode,
      'projectName': projectName,
      'constructionDate': constructionDate,
      'installedCapacity': installedCapacity,
      'location': location,
      'projectState': projectState,
      'customerName': customerName,
      'projectManager': projectManager,
      'projectDesignFile': projectDesignFile,
      'licenseFile': licenseFile,
      'acceptanceFile': acceptanceFile,
      'notes': notes,
    };
  }

  // Helper method to check if user can perform an action
  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;

    final permissions = effectivePerms(user);
    final projectPermissions = permissions[Module.projects] ?? {};

    return projectPermissions.contains(requiredPermission);
  }
}