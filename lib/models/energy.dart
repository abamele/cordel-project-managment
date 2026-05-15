import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class EnergyInvoice {
  String? invoiceNo;
  String? date;
  String? energyCompanyName;
  String? season;
  String? energyType;
  num? consuptionQuantity;
  num? unitPrice;
  num? kdvRat;
  num? amountWithoutKDV;
  num? amountWithKDV;
  String? methodOfPayment;
  String? state;
  String? pdfFile;
  String? comment;

  EnergyInvoice({
    this.invoiceNo,
    this.date,
    this.energyCompanyName,
    this.season,
    this.energyType,
    this.consuptionQuantity,
    this.unitPrice,
    this.amountWithoutKDV,
    this.kdvRat,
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
