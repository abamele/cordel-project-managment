import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:cordelprojectmanagement/models/role.dart' as role_model;
import 'package:cordelprojectmanagement/models/users.dart';
import 'package:cordelprojectmanagement/services/auth-services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'authNotifier-provider.dart';

class UserRoleProvider with ChangeNotifier {
  List<Users> _users = [];
  Map<role_model.Role, Map<role_model.Module, Set<role_model.Perm>>> _roleTemplates = {};
  bool _isLoading = true; // Change to true initially
  bool _hasError = false;
  String? _errorMessage;
  List<Users> get users => _users;
  bool get isLoading => _isLoading;
  bool get areRoleTemplatesLoaded => _roleTemplates.isNotEmpty; // Public getter

  // Initialize provider
  UserRoleProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      _isLoading = true;
      _hasError = false;
      notifyListeners();

      await _loadRoleTemplates();
      await _loadUsers();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _hasError = true;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Initialize provider
  UserProvider() {
    _loadRoleTemplates();
    _loadUsers();
  }

  // Public method to ensure templates are loaded
  Future<void> ensureRoleTemplatesLoaded() async {
    if (_roleTemplates.isEmpty) {
      await _loadRoleTemplates();
    }
  }

  // In UserRoleProvider - add debug method
  void debugRoleTemplates() {
    print('=== ROLE TEMPLATES DEBUG ===');
    _roleTemplates.forEach((role, permissions) {
      print('Role: ${role.name}');
      permissions.forEach((module, perms) {
        print('  ${module.name}: ${perms.map((p) => p.name).toList()}');
      });
    });
    print('============================');
  }
  // Load role templates from Firestore
  Future<void> _loadRoleTemplates() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('RoleTemplatesDB')
          .get();
      if (snapshot.docs.isEmpty) {
        await _createDefaultRoleTemplates(); // Create default templates
        return;
      }
      _roleTemplates = {};
      for (var doc in snapshot.docs) {
        final role = _stringToRole(doc.id);
        final permissions = doc.data()['permissions'] as Map<String, dynamic>;

        _roleTemplates[role] = {};
        permissions.forEach((moduleStr, permsList) {
          final module = _stringToModule(moduleStr);
          final perms = (permsList as List<dynamic>)
              .map((p) => _stringToPerm(p as String))
              .toSet();
          _roleTemplates[role]![module] = perms;
        });
      }
      debugRoleTemplates();
      notifyListeners();
    } catch (e) {
      print('Error loading role templates: $e');
      _useFallbackPermissions();
    }
  }
// Create default templates if they don't exist
  Future<void> _createDefaultRoleTemplates() async {
    final defaultTemplates = {
      'admin': {
        'permissions': {
          'tasks': ['view', 'create', 'edit', 'delete'],
          'offers': ['view', 'create', 'edit', 'delete'],
          'projects': ['view', 'create', 'edit', 'delete'],
          'expedition': ['view', 'create', 'edit', 'delete'],
          'maintenance': ['view', 'create', 'edit', 'delete'],
          'invoices': ['view', 'create', 'edit', 'delete'],
          'materialStock': ['view', 'create', 'edit', 'delete'],
          'reports': ['view'],
          'userAdmin': ['view', 'create', 'edit', 'delete'],
        }
      },
      'manager': {
        'permissions': {
          'tasks': ['view', 'create', 'edit'],
          'offers': ['view', 'create', 'edit'],
          'projects': ['view', 'create', 'edit'],
          'expedition': ['view', 'create', 'edit', 'delete'],
          'maintenance': ['view'],
          'invoices': ['view'],
          'materialStock': ['view'],
          'reports': ['view'],
          'userAdmin': ['view'],
        }
      },
      'technician': {
        'permissions': {
          'tasks': ['view', 'edit'],
          'projects': ['view'],
          'expedition': ['view', 'create', 'edit', 'delete'],
          'maintenance': ['view'],
          'reports': ['view'],
        }
      },
      'purchasing': {
        'permissions': {
          'projects': ['view'],
          'offers': ['view', 'create', 'edit'],
          'tasks': ['view', 'create', 'edit', 'delete'],
          'expedition': ['view', 'create', 'edit', 'delete'],
          'materialStock': ['view', 'create', 'edit',],
          'reports': ['view'],
        }
      },
      'accounting': {
        'permissions': {
          'tasks': ['view', 'create', 'edit', 'delete'],
          'expedition': ['view', 'create', 'edit', 'delete'],
          'materialStock': ['view', 'create', 'edit',],
          'invoices': ['view'],
          'reports': ['view'],
        }
      },
      'internal': {
        'permissions': {
          'projects': ['view'],
          'tasks': ['view', 'create', 'edit', 'delete'],
          'expedition': ['view', 'create', 'edit', 'delete'],
          'materialStock': ['view', 'create', 'edit',],
          'reports': ['view'],
        }
      }
    };

    final batch = FirebaseFirestore.instance.batch();
    final templatesRef = FirebaseFirestore.instance.collection('RoleTemplatesDB');

    defaultTemplates.forEach((roleName, template) {
      final docRef = templatesRef.doc(roleName);
      batch.set(docRef, template);
    });

    await batch.commit();
    //print('Default role templates created successfully!');

    // Reload templates after creating them
    await _loadRoleTemplates();
  }

  void _useFallbackPermissions() {
    _roleTemplates = {
      role_model.Role.admin: {
        for (final module in role_model.Module.values)
          module: Set<role_model.Perm>.from(role_model.Perm.values)
      },
      role_model.Role.manager: {
        role_model.Module.tasks: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.offers: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.projects: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.expedition: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.maintenance: {role_model.Perm.view},
        role_model.Module.materialStock: {role_model.Perm.view},
        role_model.Module.invoices: {role_model.Perm.view},
        role_model.Module.reports: {role_model.Perm.view},
        role_model.Module.userAdmin: {role_model.Perm.view},
      },
      role_model.Role.technician: {
        role_model.Module.tasks: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit, },
        role_model.Module.projects: {role_model.Perm.view},
        role_model.Module.expedition: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.maintenance: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
      },
      role_model.Role.purchasing: {
        role_model.Module.projects: {role_model.Perm.view},
        role_model.Module.offers: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.tasks: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.expedition: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.materialStock: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
      },
      role_model.Role.accounting: {
        role_model.Module.tasks: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.expedition: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.materialStock: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.invoices: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.reports: {role_model.Perm.view},
      },
      role_model.Role.internal: {
        role_model.Module.projects: {role_model.Perm.view},
        role_model.Module.tasks: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.expedition: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.materialStock: {role_model.Perm.view, role_model.Perm.create, role_model.Perm.edit},
        role_model.Module.reports: {role_model.Perm.view},
      },
    };

    //print('Using fallback permissions');
    notifyListeners();
  }

  // Load users from Firestore
  Future<void> _loadUsers() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('UsersDB')
          .orderBy('name')
          .get();

      _users = snapshot.docs.map((doc) {
        final data = doc.data();

        // Ensure role is properly converted
        final role = _stringToRole(data['role'] ?? 'technician');

        return Users(
          uuid: doc.id,
          name: data['name'] ?? '',
          email: data['email'] ?? '',
          role: role,
          active: data['active'] ?? true,
          lastLogin: data['lastLogin']?.toDate(),
          overrides: _parseOverrides(data['overrides']),
        );
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error loading users: $e');
    }
  }

  // Parse overrides from Firestore data
  Map<role_model.Module, Set<role_model.Perm>>? _parseOverrides(dynamic overridesData) {
    if (overridesData == null) return null;

    final Map<role_model.Module, Set<role_model.Perm>> result = {};
    final Map<String, dynamic> overridesMap = overridesData as Map<String, dynamic>;

    overridesMap.forEach((moduleStr, permsList) {
      final module = _stringToModule(moduleStr);
      final perms = (permsList as List<dynamic>)
          .map((p) => _stringToPerm(p as String))
          .toSet();
      result[module] = perms;
    });

    return result;
  }

  // Convert overrides to Firestore format
  Map<String, dynamic> _overridesToFirestore(Map<role_model.Module, Set<role_model.Perm>>? overrides) {
    if (overrides == null) return {};

    final Map<String, dynamic> result = {};
    overrides.forEach((module, perms) {
      result[module.name] = perms.map((p) => p.name).toList();
    });

    return result;
  }

  // Add new user
  // Ensure role templates are loaded before adding users
  Future<void> addUser(Users user) async {
    try {
      // Ensure role templates are loaded first
      if (_roleTemplates.isEmpty) {
        await _loadRoleTemplates();
      }

      // 1. Create user in Firebase Authentication
      User? authUser = await Authentication().createAuthUser(user.email!, user.password!);

      if (authUser == null) {
        throw Exception('Firebase Auth kullanıcısı oluşturulamadı');
      }

      // 2. Create user document in Firestore
      final newUser = Users(
        uuid: authUser.uid,
        password: user.password,
        name: user.name,
        email: user.email,
        role: user.role,
        active: user.active,
        lastLogin: null,
        overrides: {},
      );

      await FirebaseFirestore.instance
          .collection('UsersDB')
          .doc(authUser.uid)
          .set(newUser.toMap());

      // 3. Add to local list and refresh
      _users.add(newUser);
      await _loadUsers(); // Reload to ensure proper data structure
      notifyListeners();

      //print('Kullanıcı başarıyla oluşturuldu: ${authUser.uid}');

    } on FirebaseAuthException catch (e) {
      // ... error handling ...
    } catch (e) {
      throw Exception('Kullanıcı eklenirken hata oluştu: $e');
    }
  }

  // Update user
  Future<void> updateUser(Users user, context) async {
    try {
      await FirebaseFirestore.instance
          .collection('UsersDB')
          .doc(user.uuid)
          .update({
        'name': user.name,
        //'password': user.password,
        'email': user.email,
        'role': user.role?.name,
        'active': user.active,
        'overrides': _overridesToFirestore(user.overrides),
      });

      // Update local list
      final index = _users.indexWhere((u) => u.uuid == user.uuid);
      if (index != -1) {
        _users[index] = user;
      }

      notifyListeners();
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Başarıyla Kaydedildi.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
      // If the updated user is currently logged in, refresh their session
      final auth = FirebaseAuth.instance;
      final currentUser = auth.currentUser;

      if (currentUser != null && currentUser.uid == user.uuid) {
        print('User ${user.name} permissions updated - refreshing session...');

        // This will trigger a refresh for the currently logged-in user
        final authNotifier = Provider.of<AuthNotifier>(context, listen: false);
        //await authNotifier.refreshCurrentUser();
      }

    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  // Improve effectivePerms with better fallback handling
  Map<role_model.Module, Set<role_model.Perm>> effectivePerms(Users user) {
    final base = <role_model.Module, Set<role_model.Perm>>{};

    // Initialize all modules with empty permissions first
    for (final module in role_model.Module.values) {
      base[module] = <role_model.Perm>{};
    }

    // Get template permissions
    final templatePermissions = _roleTemplates[user.role] ?? _getDefaultPermissions(user.role);

    // Apply template permissions
    templatePermissions.forEach((module, perms) {
      base[module] = Set<role_model.Perm>.from(perms);
    });

    // Apply overrides if they exist (completely replace template permissions for that module)
    if (user.overrides != null && user.overrides!.isNotEmpty) {
      user.overrides!.forEach((module, perms) {
        base[module] = Set<role_model.Perm>.from(perms);
      });
    }

    // Debug output
    print('=== EFFECTIVE PERMISSIONS FOR ${user.name} (${user.role?.name}) ===');
    base.forEach((module, perms) {
      if (perms.isNotEmpty) {
        print('${module.name}: ${perms.map((p) => p.name).toList()}');
      }
    });
    print('============================================');

    return base;
  }

  // Default permissions if templates aren't loaded
  Map<role_model.Module, Set<role_model.Perm>> _getDefaultPermissions(role_model.Role? role) {
    final defaultPerms = <role_model.Module, Set<role_model.Perm>>{};

    for (final module in role_model.Module.values) {
      defaultPerms[module] = <role_model.Perm>{};
    }

    // Add basic view permissions as default
    switch (role) {
      case role_model.Role.admin:
        for (final module in role_model.Module.values) {
          defaultPerms[module]!.add(role_model.Perm.view);
        }
        break;
      case role_model.Role.manager:
        defaultPerms[role_model.Module.tasks]!.add(role_model.Perm.view);
        defaultPerms[role_model.Module.offers]!.add(role_model.Perm.view);
        break;
      case role_model.Role.technician:
        defaultPerms[role_model.Module.tasks]!.add(role_model.Perm.view);
        break;
      case role_model.Role.purchasing:
        defaultPerms[role_model.Module.materialStock]!.add(role_model.Perm.view);
        break;
      case role_model.Role.accounting:
        defaultPerms[role_model.Module.tasks]!.add(role_model.Perm.view);
        break;
      case role_model.Role.internal:
        defaultPerms[role_model.Module.tasks]!.add(role_model.Perm.view);
        break;
      default:
        defaultPerms[role_model.Module.tasks]!.add(role_model.Perm.view);
    }

    return defaultPerms;
  }

  // Helper methods for string conversion
  role_model.Role _stringToRole(String roleStr) {
    return role_model.Role.values.firstWhere(
          (r) => r.name == roleStr,
      orElse: () => role_model.Role.technician,
    );
  }

  role_model.Module _stringToModule(String moduleStr) {
    return role_model.Module.values.firstWhere(
          (m) => m.name == moduleStr,
      orElse: () => role_model.Module.tasks,
    );
  }

  role_model.Perm _stringToPerm(String permStr) {
    return role_model.Perm.values.firstWhere(
          (p) => p.name == permStr,
      orElse: () => role_model.Perm.view,
    );
  }

  // Get user by ID
  Users? getUserById(String id) {
    return _users.firstWhere((user) => user.uuid == id);
  }

  // Get user by email
  Users? getUserByEmail(String email) {
    return _users.firstWhere((user) => user.email == email);
  }

  // Refresh data
  Future<void> refresh() async {
    await _loadRoleTemplates();
    await _loadUsers();
  }
}