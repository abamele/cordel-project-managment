import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class InvoiceCategory {
   String? id;
   String? categoryName;
   String? incomingOutgoingInvoice;

   InvoiceCategory({this.id, this.categoryName, this.incomingOutgoingInvoice,});

   // Helper method to check if user can perform an action
   static bool canUserPerformAction(Users? user, Perm requiredPermission) {
      if (user == null) return false;

      final permissions = effectivePerms(user);
      final offerPermissions = permissions[Module.invoices] ?? {};

      return offerPermissions.contains(requiredPermission);
   }
}