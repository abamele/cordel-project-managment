import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class StockCategory {
  String? id;
  String? categoryName;

  StockCategory({this.id, this.categoryName});

  // Helper method to check if user can perform an action
  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;

    final permissions = effectivePerms(user);
    final offerPermissions = permissions[Module.materialStock] ?? {};

    return offerPermissions.contains(requiredPermission);
  }
}