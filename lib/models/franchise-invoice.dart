import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class FranchiseInvoice {
  String? invoiceNo;
  String? date;
  String? companyName;
  String? policyNo;
  String? franchiseType;
  String? franchiseStartDate;
  String? franchiseEndDate;
  num? quantity;
  num? unitPrice;
  num? kdvRat;
  num? amountKDV;
  num? amountWithoutKDV;
  num? amountWithKDV;
  String? methodOfPayment;
  String? state;
  String? pdfFile;
  String? comment;

  FranchiseInvoice({
    this.invoiceNo,
    this.date,
    this.companyName,
    this.policyNo,
    this.franchiseType,
    this.franchiseStartDate,
    this.franchiseEndDate,
    this.quantity,
    this.unitPrice,
    this.amountWithoutKDV,
    this.kdvRat,
    this.amountKDV,
    this.amountWithKDV,
    this.methodOfPayment,
    this.state,
    this.pdfFile,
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
