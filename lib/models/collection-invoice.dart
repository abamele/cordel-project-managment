import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class CollectionInvoice {
  String? collectionInvoiceID;
  String? collectionNo;
  String? date;
  String? createdAt;
  String? customerName;
  String? invoiceNo;
  num? amount;
  num? remainingBalance;
  String? methodOfPayment;
  String? state;
  String? doviz;
  String? persResponsible;
  String? comment;

  CollectionInvoice(
      {this.collectionInvoiceID,
        this.collectionNo,
        this.date,
        this.createdAt,
        this.customerName,
        this.invoiceNo,
        this.amount,
        this.remainingBalance,
        this.methodOfPayment,
        this.state,
        this.doviz,
        this.persResponsible,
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
