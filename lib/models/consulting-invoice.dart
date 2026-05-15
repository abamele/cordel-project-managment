import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class ConsultingInvoice {
  String? invoiceNo;
  String? date;
  String? customerName;
  String? consultingType;
  String? workingTime;
  num? unitPrice;
  num? amountWithoutKDV;
  num? kdvRat;
  num? amountWithKDV;
  String? paymentState;
  String? pdfFile;
  String? comment;

  ConsultingInvoice({
    this.invoiceNo,
    this.date,
    this.customerName,
    this.consultingType,
    this.workingTime,
    this.unitPrice,
    this.amountWithoutKDV,
    this.kdvRat,
    this.amountWithKDV,
    this.paymentState,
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
