import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/role.dart';
import '../models/users.dart';
import '../providers/user-role-provider.dart';
import 'add-new-user.dart';
import 'user-authorization-details.dart';

class RoleAuthorization extends StatefulWidget {
  const RoleAuthorization({super.key});

  @override
  State<RoleAuthorization> createState() => _RoleAuthorizationState();
}

class _RoleAuthorizationState extends State<RoleAuthorization> {
  final TextEditingController _search = TextEditingController();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserRoleProvider>(context);
    final users = userProvider.users;

    final filtered = users
        .where((u) =>
            u.name!.toLowerCase().contains(_search.text.toLowerCase()) ||
            u.email!.toLowerCase().contains(_search.text.toLowerCase()))
        .toList();

    final selected = filtered.isEmpty
        ? null
        : filtered[_selectedIndex.clamp(0, filtered.length - 1)];

    return Scaffold(
      body: Responsive(
        mobile: userProvider.isLoading && users.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        'Kullanıcılar',
                        style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: TextField(
                        controller: _search,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: 'Kullanıcı ara (ad/e-posta)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(8),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final u = filtered[index];
                          final selectedTile = index == _selectedIndex;
                          return InkWell(
                            //onTap: () => setState(() => _selectedIndex = index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                /*color: selectedTile
                                    ? Theme.of(context)
                                        .colorScheme
                                        .primaryContainer
                                    : Theme.of(context).colorScheme.surface,*/
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Theme.of(context).dividerColor,
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    child: Text(u.name!.isNotEmpty
                                        ? u.name!
                                            .trim()
                                            .split(' ')
                                            .map((e) => e[0])
                                            .take(2)
                                            .join()
                                        : '?'),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(u.name!,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600, fontSize: 12)),
                                        Text(u.email!,
                                            style: TextStyle(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.color,
                                              fontSize: 10
                                            )),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _roleChipColor(context, u.role!),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(roleLabel(u.role!),
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.white)),
                                  ),
                                  SizedBox(
                                    width: 15,
                                  ),
                                  InkWell(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text("Görüntüle",
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.white)),
                                    ),
                                    onTap: () {
                                      print(
                                          'Navigating with user: ${u.name} (${u.uuid})');
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              UserAuthorizationDetail(user: u),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _onAddUser(),
                          icon: const Icon(Icons.person_add),
                          label: const Text('Kullanıcı Ekle'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        tablet: Container(),
        desktop: userProvider.isLoading && users.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Row(
                children: [
                  // LEFT – USER LIST
                  SizedBox(
                    width: 360,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: TextField(
                            controller: _search,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search),
                              hintText: 'Kullanıcı ara (ad/e-posta)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.all(8),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 6),
                            itemBuilder: (context, index) {
                              final u = filtered[index];
                              final selectedTile = index == _selectedIndex;
                              return InkWell(
                                onTap: () =>
                                    setState(() => _selectedIndex = index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: selectedTile
                                        ? Theme.of(context)
                                            .colorScheme
                                            .primaryContainer
                                        : Theme.of(context).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Theme.of(context).dividerColor,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        child: Text(u.name!.isNotEmpty
                                            ? u.name!
                                                .trim()
                                                .split(' ')
                                                .map((e) => e[0])
                                                .take(2)
                                                .join()
                                            : '?'),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(u.name!,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w600)),
                                            Text(u.email!,
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.color,
                                                )),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color:
                                              _roleChipColor(context, u.role!),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(roleLabel(u.role!),
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.white)),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _onAddUser(),
                              icon: const Icon(Icons.person_add),
                              label: const Text('Kullanıcı Ekle'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),

                  // RIGHT – DETAIL & PERMISSIONS
                  Expanded(
                    child: selected == null
                        ? const Center(
                            child: Text('Kullanıcı bulunamadı'),
                          )
                        : UserDetailPane(
                            key: ValueKey(selected.uuid),
                            user: selected,
                            onChanged: (updated) {
                              userProvider.updateUser(updated, context);
                            },
                          ),
                  )
                ],
              ),
      ),
    );
  }

  Color _roleChipColor(BuildContext context, Role role) {
    final cs = Theme.of(context).colorScheme;
    switch (role) {
      case Role.admin:
        return cs.primary;
      case Role.manager:
        return cs.tertiary;
      case Role.technician:
        return cs.secondary;
      case Role.purchasing:
        return Colors.grey;
      case Role.accounting:
        return Colors.purple;
      case Role.internal:
        return Colors.brown;
    }
  }

  void _onAddUser() {
    showDialog(
      context: context,
      builder: (context) => AddUserDialog(
        onUserAdded: (Users newUser) async {
          try {
            final userProvider =
                Provider.of<UserRoleProvider>(context, listen: false);
            await userProvider.addUser(newUser);

            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    '${newUser.name} başarıyla oluşturuldu. Artık giriş yapabilir.'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 3),
              ),
            );

            // Update selected index
            setState(() {
              _selectedIndex = userProvider.users.length - 1;
            });

            Navigator.of(context).pop();
          } catch (e) {
            // Show error message but keep the dialog open
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Hata: $e'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 3),
              ),
            );

            // Don't pop the dialog on error so user can fix issues
            throw e; // Re-throw to prevent dialog from closing
          }
        },
      ),
    );
  }
}

// Renamed from _UserDetailPane to UserDetailPane (removed underscore)
class UserDetailPane extends StatefulWidget {
  final Users user;
  final ValueChanged<Users> onChanged;

  const UserDetailPane(
      {super.key, required this.user, required this.onChanged});

  @override
  State<UserDetailPane> createState() => _UserDetailPaneState();
}

class _UserDetailPaneState extends State<UserDetailPane> {
  late Users _editing;

  @override
  void initState() {
    super.initState();
    _editing = Users(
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
    final eff = userProvider.effectivePerms(_editing);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: _editing.name),
                  decoration: const InputDecoration(hintText: 'Ad Soyad'),
                  onChanged: (v) => _editing.name = v,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: _editing.email),
                  decoration: const InputDecoration(hintText: 'E-posta'),
                  onChanged: (v) => _editing.email = v,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              DropdownButton<Role>(
                value: _editing.role,
                onChanged: (r) {
                  if (r == null) return;
                  setState(() {
                    _editing.role = r;
                  });
                },
                items: Role.values
                    .map((r) => DropdownMenuItem(
                          value: r,
                          child: Text('Rol: ${roleLabel(r)}'),
                        ))
                    .toList(),
              ),
              const SizedBox(width: 24),
              Row(children: [
                const Text('Aktif'),
                Switch(
                  value: _editing.active,
                  onChanged: (v) => setState(() => _editing.active = v),
                ),
              ]),
              const Spacer(),
              if (_editing.lastLogin != null)
                Text('Son giriş: ${_formatDateTime(_editing.lastLogin!)}',
                    style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Yetkiler',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(width: 12),
              Tooltip(
                message:
                    'Rol şablonunu uygula ve kullanıcıya özel değişiklikleri sıfırla',
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _editing.overrides = null);
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Rol Varsayılanına Dön'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          PermissionMatrix(
            effective: eff,
            onToggle: (module, perm, value) {
              setState(() {
                _editing.overrides ??= userProvider.effectivePerms(_editing);
                final set = _editing.overrides![module] ?? <Perm>{};
                if (value) {
                  set.add(perm);
                } else {
                  set.remove(perm);
                }
                _editing.overrides![module] = set;
              });
            },
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              FilledButton.icon(
                onPressed: () => widget.onChanged(_editing),
                icon: const Icon(Icons.save),
                label: const Text('Kaydet'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _editing = Users(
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
                },
                icon: const Icon(Icons.undo),
                label: const Text('İptal'),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 12),
          Text('Erişim Kontrolü',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              GateButton(
                label: 'Projeler sayfasını görüntüle',
                module: Module.projects,
                perm: Perm.view,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Proje Oluşur',
                module: Module.projects,
                perm: Perm.create,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Proje Sil',
                module: Module.projects,
                perm: Perm.delete,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Teklifler sayfasını görüntüle',
                module: Module.offers,
                perm: Perm.view,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Teklifler Oluşur',
                module: Module.offers,
                perm: Perm.create,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Teklifler Sil',
                module: Module.offers,
                perm: Perm.delete,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Görev sayfasını görüntüle',
                module: Module.tasks,
                perm: Perm.view,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Görev Oluşur',
                module: Module.tasks,
                perm: Perm.create,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Görev Sil',
                module: Module.tasks,
                perm: Perm.delete,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Keşif Takvimi sayfasını görüntüle',
                module: Module.expedition,
                perm: Perm.view,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Keşif Takvimi Oluşur',
                module: Module.expedition,
                perm: Perm.create,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Keşif Takvimi Sil',
                module: Module.expedition,
                perm: Perm.delete,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Stok / Depo sayfasını görüntüle',
                module: Module.materialStock,
                perm: Perm.view,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Stok / Depo Oluşur',
                module: Module.materialStock,
                perm: Perm.create,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Stok / Depo Sil',
                module: Module.materialStock,
                perm: Perm.delete,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Montaj Ekibi / Bakım sayfasını görüntüle',
                module: Module.maintenance,
                perm: Perm.view,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Montaj Ekibi / Bakım Oluşur',
                module: Module.maintenance,
                perm: Perm.create,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Montaj Ekibi / Bakım Sil',
                module: Module.maintenance,
                perm: Perm.delete,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Faturalar ve Ödemeler sayfasını görüntüle',
                module: Module.invoices,
                perm: Perm.view,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Faturalar ve Ödemeler Oluşur',
                module: Module.invoices,
                perm: Perm.create,
                user: _editing,
                userProvider: userProvider,
              ),
              GateButton(
                label: 'Faturalar ve Ödemeler Sil',
                module: Module.invoices,
                perm: Perm.delete,
                user: _editing,
                userProvider: userProvider,
              ),

              GateButton(
                label: 'Kullanıcıyı sil',
                module: Module.userAdmin,
                perm: Perm.delete,
                user: _editing,
                userProvider: userProvider,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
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
      for (final p in Perm.values) DataColumn(label: Text(permLabel(p))),
    ];

    final rows = Module.values.map((m) {
      final granted = effective[m] ?? <Perm>{};
      return DataRow(cells: [
        DataCell(Text(moduleLabel(m))),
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
          child: DataTable(columns: columns, rows: rows),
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
