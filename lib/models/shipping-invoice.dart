import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class ShippingInvoice{
  String? invoiceNo;
  String? date;
  String? companyName;
  String? shippingNo;
  String? productDetail;
  String? shippingType;
  String? vehicleType;
  num? quantity;
  num? unitPrice;
  num? amountWithoutKDV;
  num? kdvRat;
  num? amountWithKDV;
  String? methodOfPayment;
  String? state;
  String? pdfFile;
  String? comment;

  ShippingInvoice({
    this.invoiceNo,
    this.date,
    this.companyName,
    this.shippingNo,
    this.productDetail,
    this.shippingType,
    this.vehicleType,
    this.quantity,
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