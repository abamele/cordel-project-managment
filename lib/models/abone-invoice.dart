import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class AboneInvoice {
  String? aboneID;
  String? invoiceNo;
  String? date;
  //String? createdAt;
  String? companyName;
  String? serviceType;
  String? season;
  num? unit;
  num? unitPrice;
  num? kdvRat;
  num? amountKDV;
  num? amountWithoutKDV;
  num? amountWithKDV;
  String? methodOfPayment;
  String? state;
  String? comment;

  AboneInvoice({
    this.aboneID,
    this.invoiceNo,
    this.date,
    //this.createdAt,
    this.companyName,
    this.serviceType,
    this.season,
    this.unit,
    this.unitPrice,
    this.kdvRat,
    this.amountKDV,
    this.amountWithoutKDV,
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
