import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class ServiceInvoice {
  String? invoiceNo;
  String? date;
  String? companyName;
  String? serviceType;
  String? serviceDuration;
  num? amountWithoutKDV;
  num? kdvRat;
  num? amountWithKDV;
  String? state;
  String? comment;

  ServiceInvoice({
    this.invoiceNo,
    this.date,
    this.companyName,
    this.serviceType,
    this.serviceDuration,
    this.amountWithoutKDV,
    this.kdvRat,
    this.amountWithKDV,
    this.state,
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
