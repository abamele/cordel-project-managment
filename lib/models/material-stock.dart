import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class MaterialStock {
  String? materialCode;
  String? materilaName;
  String? model;
  String? unit;
  String? stockQt;
  String? entryQt;
  String? outputQt;
  String? date;
  String? time;
  String? location;
  String? persResponsible;
  String? comment;
  String? categoryName;
  int? criticalLevel;

  MaterialStock({
    this.materialCode,
    this.materilaName,
    this.model,
    this.unit,
    this.stockQt,
    this.entryQt,
    this.outputQt,
    this.date,
    this.time,
    this.location,
    this.persResponsible,
    this.comment,
    this.categoryName,
    this.criticalLevel,
  });

  // Helper method to check if user can perform an action
  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;

    final permissions = effectivePerms(user);
    final projectPermissions = permissions[Module.materialStock] ?? {};

    return projectPermissions.contains(requiredPermission);
  }
}
