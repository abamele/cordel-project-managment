import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class MaintenanceServiceInvoice {
  String? invoiceNo;
  String? date;
  String? companyName;
  String? jobCode;
  String? serviceType;
  String? pdfFile;
  num? amountWithoutKDV;
  num? unit;
  num? unitPrice;
  num? kdvRat;
  num? amountWithKDV;
  String? methodOfPayment;
  String? state;
  String? comment;

  MaintenanceServiceInvoice({
    this.invoiceNo,
    this.date,
    this.companyName,
    this.jobCode,
    this.serviceType,
    this.pdfFile,
    this.amountWithoutKDV,
    this.unit,
    this.unitPrice,
    this.kdvRat,
    this.amountWithKDV,
    this.methodOfPayment,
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
