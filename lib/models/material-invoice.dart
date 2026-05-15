import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class MaterialInvoice {
  String? invoiceNo;
  String? date;
  String? companyName;
  String? productName;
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

  MaterialInvoice({
    this.invoiceNo,
    this.date,
    this.companyName,
    this.productName,
    this.quantity,
    this.unitPrice,
    this.kdvRat,
    this.amountKDV,
    this.amountWithoutKDV,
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
