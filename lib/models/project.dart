import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class ProjectModel {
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

  ProjectModel({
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

  // Helper method to check if user can perform an action
  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;

    final permissions = effectivePerms(user);
    final projectPermissions = permissions[Module.projects] ?? {};

    return projectPermissions.contains(requiredPermission);
  }
}
