import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class ReturnInvoice {
  String? returnInvoiceID;
  String? returnNo;
  String? date;
  String? companyName;
  String? invoiceNo;
  String? materialName;
  num? unitPrice;
  num? quantity;
  num? kdvRat;
  num? amountWithKDV;
  String? returnCause;

  ReturnInvoice({
    this.returnInvoiceID,
    this.returnNo,
    this.date,
    this.companyName,
    this.invoiceNo,
    this.materialName,
    this.quantity,
    this.unitPrice,
    this.kdvRat,
    this.amountWithKDV,
    this.returnCause,
  });

  // Helper method to check if user can perform an action
  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;

    final permissions = effectivePerms(user);
    final offerPermissions = permissions[Module.invoices] ?? {};

    return offerPermissions.contains(requiredPermission);
  }
}
