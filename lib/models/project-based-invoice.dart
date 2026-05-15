import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class ProjectBasedInvoice {
  String? projeID;
  String? invoiceNo;
  String? projectName;
  String? companyName;
  String? date;
  String? createdAt;
  String? taxNoOrTCNo;
  num? amountWithoutKDV;
  num? kdvRat;
  num? amountWithKDV;
  String? methodOfPayment;
  String? state;
  String? file;
  String? comment;

  ProjectBasedInvoice(
      {this.projeID,
        this.invoiceNo,
        this.projectName,
        this.companyName,
        this.date,
        this.createdAt,
        this.taxNoOrTCNo,
        this.amountWithoutKDV,
        this.kdvRat,
        this.amountWithKDV,
        this.methodOfPayment,
        this.state,
        this.file,
        this.comment,
      });

  // Helper method to check if user can perform an action
  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;

    final permissions = effectivePerms(user);
    final offerPermissions = permissions[Module.invoices] ?? {};

    return offerPermissions.contains(requiredPermission);
  }
}
