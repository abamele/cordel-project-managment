// permission_gate.dart
import 'package:cordelprojectmanagement/screens/tests/test2.dart';
import 'package:flutter/material.dart';

class PermissionGate extends StatelessWidget {
  final AppUserT? user;
  final Module module;
  final Perm perm;
  final Widget child;
  final Widget? deniedChild;

  const PermissionGate({ 
    super.key,
    required this.user,
    required this.module,
    required this.perm,
    required this.child,
    this.deniedChild,
  });

  @override
  Widget build(BuildContext context) {
    final hasPermission = _checkPermission(user, module, perm);

    if (hasPermission) {
      return child;
    }

    return deniedChild ?? const SizedBox.shrink();
  }

  bool _checkPermission(AppUserT? user, Module module, Perm perm) {
    if (user == null) return false;
    if (!user.active) return false;

    final eff = effectivePerms(user);
    return (eff[module] ?? {}).contains(perm);
  }
}

// Kullanım kolaylığı için extension
extension PermissionExtension on BuildContext {
  bool hasPermission(AppUserT? user, Module module, Perm perm) {
    if (user == null) return false;
    if (!user.active) return false;

    final eff = effectivePerms(user);
    return (eff[module] ?? {}).contains(perm);
  }
}