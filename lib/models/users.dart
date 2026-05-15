// In models/users.dart
import 'role.dart' as role_model;

class Users {
  String? uuid;
  String? name;
  String? email;
  String? password;
  role_model.Role? role;
  bool active;
  DateTime? lastLogin;
  Map<role_model.Module, Set<role_model.Perm>>? overrides;

  Users({
    this.uuid,
    this.name,
    this.email,
    this.password,
    this.role,
    this.active = true,
    this.lastLogin,
    this.overrides,
  });

  // Convert to map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uuid': uuid,
      'name': name,
      'email': email,
      'password': password,
      'role': role?.name,
      'active': active,
      'lastLogin': lastLogin,
      'overrides': _overridesToFirestoreFormat(overrides), // Changed this line
    };
  }

  Map<String, dynamic> _overridesToFirestoreFormat(
      Map<role_model.Module, Set<role_model.Perm>>? overrides) {
    if (overrides == null) return {};

    final Map<String, dynamic> result = {};
    overrides.forEach((module, perms) {
      result[module.name] = perms.map((p) => p.name).toList();
    });
    return result;
  }

  factory Users.fromMap(Map<String, dynamic> map) {
    return Users(
      uuid: map['uuid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      role: _stringToRole(map['role'] ?? ''),
      active: map['active'] ?? true,
      lastLogin: map['lastLogin']?.toDate(),
      overrides: _mapToOverrides(map['overrides'] ?? ''),
    );
  }

  static role_model.Role _stringToRole(String? roleStr) {
    if (roleStr == null) return role_model.Role.technician;
    return role_model.Role.values.firstWhere(
      (r) => r.name == roleStr,
      orElse: () => role_model.Role.technician,
    );
  }

  static Map<role_model.Module, Set<role_model.Perm>>? _mapToOverrides(
      dynamic overridesData) {
    if (overridesData == null) return null;

    final Map<role_model.Module, Set<role_model.Perm>> result = {};
    final Map<String, dynamic> overridesMap =
        overridesData as Map<String, dynamic>;

    overridesMap.forEach((moduleStr, permsList) {
      final module = _stringToModule(moduleStr);
      final perms = (permsList as List<dynamic>)
          .map((p) => _stringToPerm(p as String))
          .toSet();
      result[module] = perms;
    });

    return result;
  }

  static role_model.Module _stringToModule(String moduleStr) {
    return role_model.Module.values.firstWhere(
      (m) => m.name == moduleStr,
      orElse: () => role_model.Module.tasks,
    );
  }

  static role_model.Perm _stringToPerm(String permStr) {
    return role_model.Perm.values.firstWhere(
      (p) => p.name == permStr,
      orElse: () => role_model.Perm.view,
    );
  }
}
