import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class RentInvoice {
  String? rentInvoiceID;
  String? invoiceNo;
  String? date;
  String? companyName;
  String? place;
  String? season;
  num? quantity;
  num? unitPrice;
  num? amountWithoutKDV;
  num? kdvRat;
  num? amountWithKDV;
  String? methodOfPayment;
  String? state;
  String? comment;

  RentInvoice({
    this.rentInvoiceID,
    this.invoiceNo,
    this.date,
    this.companyName,
    this.place,
    this.season,
    this.quantity,
    this.unitPrice,
    this.amountWithoutKDV,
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
