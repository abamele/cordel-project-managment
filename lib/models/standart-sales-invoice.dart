import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class StandartSalesInvoice {
  String? salesID;
  String? invoiceNo;
  String? date;
  String? createdAt;
  String? customerName;
  String? product;
  num? unitPrice;
  String? quantity;
  num? kdvRat;
  num? amountWithKDV;
  String? methodOfPayment;
  String? state;
  String? comment;

  StandartSalesInvoice({
    this.invoiceNo,
    this.date,
    this.createdAt,
    this.customerName,
    this.product,
    this.unitPrice,
    this.quantity,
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
