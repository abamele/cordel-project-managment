import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/role.dart';
import '../models/users.dart';
import '../providers/user-role-provider.dart';

class UserAuthorizationDetail extends StatefulWidget {
  final Users user;
  const UserAuthorizationDetail({super.key, required this.user});

  @override
  State<UserAuthorizationDetail> createState() =>
      _UserAuthorizationDetailState();
}

class _UserAuthorizationDetailState extends State<UserAuthorizationDetail> {
  late Users _editingUser;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Create a copy of the user for editing
    _editingUser = Users(
      uuid: widget.user.uuid,
      name: widget.user.name,
      email: widget.user.email,
      password: widget.user.password,
      role: widget.user.role,
      active: widget.user.active,
      lastLogin: widget.user.lastLogin,
      overrides: widget.user.overrides == null
          ? null
          : {
              for (var e in widget.user.overrides!.entries) e.key: {...e.value}
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserRoleProvider>(context);
    final effectivePermissions = userProvider.effectivePerms(_editingUser);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff161f46),
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          '${_editingUser.name} - Yetkilendirme',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveChanges,
            tooltip: 'Değişiklikleri Kaydet',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // User Basic Information
              _buildUserInfoSection(),
              const SizedBox(height: 24),

              // Role and Status
              _buildRoleStatusSection(),
              const SizedBox(height: 24),

              // Permissions Matrix
              _buildPermissionsSection(userProvider, effectivePermissions),
              const SizedBox(height: 24),

              // Action Buttons
              _buildActionButtons(userProvider),
              const SizedBox(height: 24),

              // Access Control Test
              _buildAccessControlTestSection(userProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfoSection() {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kullanıcı Bilgileri',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _editingUser.name,
              decoration: const InputDecoration(
                hintText: 'Ad Soyad',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Lütfen bir isim girin';
                }
                return null;
              },
              onChanged: (value) => _editingUser.name = value,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _editingUser.email,
              decoration: const InputDecoration(
                hintText: 'E-posta',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Lütfen e-posta adresi girin';
                }
                if (!value.contains('@')) {
                  return 'Geçerli bir e-posta adresi girin';
                }
                return null;
              },
              onChanged: (value) => _editingUser.email = value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleStatusSection() {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rol ve Durum',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<Role>(
                    value: _editingUser.role,
                    decoration: const InputDecoration(
                      hintText: 'Kullanıcı Rolü',
                      border: OutlineInputBorder(),
                    ),
                    items: Role.values.map((Role role) {
                      return DropdownMenuItem<Role>(
                        value: role,
                        child: Text(
                          roleLabel(role),
                          style: TextStyle(
                            color: _getRoleColor(role),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (Role? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _editingUser.role = newValue;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SwitchListTile(
                    title: const Text('Hesap Aktif'),
                    value: _editingUser.active,
                    onChanged: (bool value) {
                      setState(() {
                        _editingUser.active = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            if (_editingUser.lastLogin != null) ...[
              const SizedBox(height: 12),
              Text(
                'Son giriş: ${_formatDateTime(_editingUser.lastLogin!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsSection(UserRoleProvider userProvider,
      Map<Module, Set<Perm>> effectivePermissions) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'İzinler',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                Tooltip(
                  message: 'Rol şablonunu uygula ve özel izinleri sıfırla',
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _editingUser.overrides = null;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'İzinler rol varsayılanlarına sıfırlandı')),
                      );
                    },
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Varsayılana Dön'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PermissionMatrix(
              effective: effectivePermissions,
              onToggle: (module, perm, value) {
                setState(() {
                  _editingUser.overrides ??= {};
                  final set = _editingUser.overrides![module] ?? <Perm>{};
                  if (value) {
                    set.add(perm);
                  } else {
                    set.remove(perm);
                  }
                  _editingUser.overrides![module] = set;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(UserRoleProvider userProvider) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _saveChanges,
            icon: const Icon(Icons.save),
            label: const Text('Kaydet'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _resetChanges,
            icon: const Icon(Icons.undo),
            label: const Text('İptal Et'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccessControlTestSection(UserRoleProvider userProvider) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Erişim Kontrol Testi',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              'Aşağıdaki butonlar bu kullanıcının izinlerini test etmenizi sağlar:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTestButton(
                  'Projeleri Görüntüle',
                  Module.projects,
                  Perm.view,
                  userProvider,
                ),
                _buildTestButton(
                  'Proje Oluştur',
                  Module.projects,
                  Perm.create,
                  userProvider,
                ),
                _buildTestButton(
                  'Teklifleri Görüntüle',
                  Module.offers,
                  Perm.view,
                  userProvider,
                ),
                _buildTestButton(
                  'Kullanıcı Sil',
                  Module.userAdmin,
                  Perm.delete,
                  userProvider,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestButton(
      String label, Module module, Perm perm, UserRoleProvider userProvider) {
    final hasPermission =
        (userProvider.effectivePerms(_editingUser)[module] ?? {})
            .contains(perm);

    return Tooltip(
      message: hasPermission ? 'İzin verildi' : 'İzin reddedildi',
      child: ElevatedButton.icon(
        onPressed: hasPermission
            ? () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$label izni verildi')),
                );
              }
            : null,
        icon: Icon(hasPermission ? Icons.lock_open : Icons.lock),
        label: Text(
          label,
          style: TextStyle(color: Colors.white, fontSize: 12),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: hasPermission ? Colors.green : Colors.grey,
        ),
      ),
    );
  }

  Color _getRoleColor(Role role) {
    switch (role) {
      case Role.admin:
        return Colors.red;
      case Role.manager:
        return Colors.blue;
      case Role.technician:
        return Colors.green;
      case Role.purchasing:
        return Colors.grey;
      case Role.accounting:
        return Colors.purple;
      case Role.internal:
        return Colors.brown;
    }
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  void _saveChanges() {
    if (_formKey.currentState?.validate() ?? false) {
      final userProvider =
          Provider.of<UserRoleProvider>(context, listen: false);
      userProvider.updateUser(_editingUser, context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Değişiklikler kaydedildi')),
      );
    }
  }

  void _resetChanges() {
    setState(() {
      _editingUser = Users(
        uuid: widget.user.uuid,
        name: widget.user.name,
        email: widget.user.email,
        //password: widget.user.password,
        role: widget.user.role,
        active: widget.user.active,
        lastLogin: widget.user.lastLogin,
        overrides: widget.user.overrides == null
            ? null
            : {
                for (var e in widget.user.overrides!.entries)
                  e.key: {...e.value}
              },
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Değişiklikler iptal edildi')),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}

class PermissionMatrix extends StatelessWidget {
  final Map<Module, Set<Perm>> effective;
  final void Function(Module module, Perm perm, bool value) onToggle;

  const PermissionMatrix({
    super.key,
    required this.effective,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final columns = <DataColumn>[
      const DataColumn(label: Text('Modül')),
      for (final p in Perm.values) DataColumn(label: Text(permLabel(p),)),
    ];

    final rows = Module.values.map((m) {
      final granted = effective[m] ?? <Perm>{};
      return DataRow(cells: [
        DataCell(Text(moduleLabel(m),)),
        for (final p in Perm.values)
          DataCell(Checkbox(
            value: granted.contains(p),
            onChanged: (v) => onToggle(m, p, v ?? false),
          )),
      ]);
    }).toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(12),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
              columnSpacing: 20.0,
              //dataRowHeight: 40,
              columns: columns, rows: rows),
        ),
      ),
    );
  }
}

class GateButton extends StatelessWidget {
  final String label;
  final Module module;
  final Perm perm;
  final Users user;
  final UserRoleProvider userProvider;

  const GateButton({
    super.key,
    required this.label,
    required this.module,
    required this.perm,
    required this.user,
    required this.userProvider,
  });

  bool _allowed() {
    final eff = userProvider.effectivePerms(user);
    return (eff[module] ?? {}).contains(perm);
  }

  @override
  Widget build(BuildContext context) {
    final ok = _allowed();
    return ElevatedButton.icon(
      onPressed: ok
          ? () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('İzin verildi: $label')),
      )
          : null,
      icon: Icon(ok ? Icons.lock_open : Icons.lock),
      label: Text(label),
    );
  }
}