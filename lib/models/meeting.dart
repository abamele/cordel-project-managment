import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';
import 'package:flutter/material.dart';

class Meeting {
  Meeting({
    this.eventID,
    this.eventName,
    this.from,
    this.to,
    this.background,
    this.isAllDay,
    this.address,
    this.contactPerson,
    this.projectType,
    this.comment,
  });

  String? eventID;
  String? eventName;
  DateTime? from;
  DateTime? to;
  Color? background;
  bool? isAllDay;
  String? address;
  String? contactPerson;
  String? projectType;
  String? comment;

  // Helper method to check if user can perform an action
  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;

    final permissions = effectivePerms(user);
    final offerPermissions = permissions[Module.expedition] ?? {};

    return offerPermissions.contains(requiredPermission);
  }
}