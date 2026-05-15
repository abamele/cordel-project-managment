import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class MaintenanceService {
  String? serviceNo;
  String? date;
  String? createdAt;
  String? location;
  String? customerName;
  String? serviceType;
  String? action;
  String? materialUsed;
  String? persResponsible;
  String? state;
  String? comment;

  MaintenanceService({
    this.serviceNo,
    this.date,
    this.createdAt,
    this.location,
    this.customerName,
    this.serviceType,
    this.action,
    this.materialUsed,
    this.persResponsible,
    this.state,
    this.comment,
  });

  // Helper method to check if user can perform an action
  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;

    final permissions = effectivePerms(user);
    final offerPermissions = permissions[Module.maintenance] ?? {};

    return offerPermissions.contains(requiredPermission);
  }
}
