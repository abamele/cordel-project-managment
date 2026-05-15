import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class ProformaInvoice {
  String? proformaInvoiceID;
  String? proformaNo;
  String? date;
  String? createdAt;
  String? customerName;
  String? customerAdresse;
  num? unitPrice;
  String? quantity;
  String? validity;
  num? kdvRat;
  num? amountWithKDV;
  String? comment;

  ProformaInvoice({
    this.proformaInvoiceID,
    this.proformaNo,
    this.customerName,
    this.customerAdresse,
    this.date,
    this.createdAt,
    this.quantity,
    this.validity,
    this.unitPrice,
    this.kdvRat,
    this.amountWithKDV,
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
