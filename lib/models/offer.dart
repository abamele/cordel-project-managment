import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class Offer {
  String? id;
  String? offerDate;
  //String? time;
  String? companyName;
  String? referanceName;
  String? dc;
  String? customerName;
  String? location;
  //String? serviceName;
  //num? quantity;
  //num? unitPrice;
  //num? amountWithoutKDV;
  //num? kdvRat;
  //num? amountWithKDV;
  String? offerState;
  String? comment;

  Offer({
    this.id,
    this.offerDate,
    //this.time,
    this.companyName,
    this.referanceName,
    this.dc,
    this.customerName,
    this.location,
    //this.serviceName,
    //this.quantity,
    //this.unitPrice,
    //this.amountWithoutKDV,
    //this.kdvRat,
    //this.amountWithKDV,
    this.offerState,
    this.comment,
  });

  // Helper method to check if user can perform an action
  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;

    final permissions = effectivePerms(user);
    final offerPermissions = permissions[Module.offers] ?? {};

    return offerPermissions.contains(requiredPermission);
  }
}
