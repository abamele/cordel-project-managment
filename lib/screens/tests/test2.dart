/*import 'package:flutter/material.dart';

// ------------------------ MODELS ------------------------

enum Role { admin, manager, technician, customer }

enum Module { projects, tasks, offers, reports, userAdmin }

enum Perm { view, create, edit, delete }

String roleLabel(Role r) {
  switch (r) {
    case Role.admin:
      return 'Admin';
    case Role.manager:
      return 'Yönetici';
    case Role.technician:
      return 'Teknisyen';
    case Role.customer:
      return 'Müşteri';
  }
}

String moduleLabel(Module m) {
  switch (m) {
    case Module.projects:
      return 'Projeler';
    case Module.tasks:
      return 'Görevler';
    case Module.offers:
      return 'Teklifler';
    case Module.reports:
      return 'Raporlar';
    case Module.userAdmin:
      return 'Kullanıcı Yönetimi';
  }
}

String permLabel(Perm p) {
  switch (p) {
    case Perm.view:
      return 'Görüntüle';
    case Perm.create:
      return 'Oluştur';
    case Perm.edit:
      return 'Düzenle';
    case Perm.delete:
      return 'Sil';
  }
}

/// Rol bazlı varsayılan yetki şablonları
final Map<Role, Map<Module, Set<Perm>>> roleTemplates = {
  Role.admin: {
    for (var m in Module.values) m: Perm.values.toSet(),
  },
  Role.manager: {
    Module.projects: {Perm.view, Perm.create, Perm.edit},
    Module.tasks: {Perm.view, Perm.create, Perm.edit},
    Module.offers: {Perm.view, Perm.create, Perm.edit},
    Module.reports: {Perm.view},
    Module.userAdmin: {Perm.view},
  },
  Role.technician: {
    Module.projects: {Perm.view},
    Module.tasks: {Perm.view, Perm.edit}, // kendi görevini düzenleme senaryosu
    Module.offers: {},
    Module.reports: {},
    Module.userAdmin: {},
  },
  Role.customer: {
    Module.projects: {Perm.view}, // kendi projesi filtreli varsayım
    Module.tasks: {Perm.view},
    Module.offers: {},
    Module.reports: {Perm.view},
    Module.userAdmin: {},
  },
};

class AppUserT {
  final String id;
  String name;
  String email;
  Role role;
  bool active;
  DateTime? lastLogin;

  /// Kullanıcıya özel rol şablonundan farklılaştırılan izinler
  /// null ise sadece rol şablonuna göre yetkili kabul edilir
  Map<Module, Set<Perm>>? overrides;

  AppUserT({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.active = true,
    this.lastLogin,
    this.overrides,
  });
}

Map<Module, Set<Perm>> effectivePerms(AppUserT u) {
  final base = <Module, Set<Perm>>{};
  final tpl = roleTemplates[u.role] ?? {};
  for (final m in Module.values) {
    base[m] = {...(tpl[m] ?? <Perm>{})};
  }
  if (u.overrides != null) {
    for (final entry in u.overrides!.entries) {
      base[entry.key] = {...entry.value};
    }
  }
  return base;
}

// ------------------------ PAGE ------------------------

class AuthorizationPageT extends StatefulWidget {
  const AuthorizationPageT({super.key});

  @override
  State<AuthorizationPageT> createState() => _AuthorizationPageTState();
}

class _AuthorizationPageTState extends State<AuthorizationPageT> {
  final TextEditingController _search = TextEditingController();
  final List<AppUserT> _users = [
    AppUserT(
      id: '1',
      name: 'Ayşe Demir',
      email: 'ayse@firma.com',
      role: Role.manager,
      lastLogin: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    AppUserT(
      id: '2',
      name: 'Ali Yılmaz',
      email: 'ali@firma.com',
      role: Role.technician,
      lastLogin: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    ),
    AppUserT(
      id: '3',
      name: 'Zeynep Koç',
      email: 'zeynep@firma.com',
      role: Role.customer,
      active: true,
    ),
    AppUserT(
      id: '4',
      name: 'Admin Kullanıcı',
      email: 'admin@firma.com',
      role: Role.admin,
      active: true,
    ),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final filtered = _users
        .where((u) => u.name.toLowerCase().contains(_search.text.toLowerCase()) ||
        u.email.toLowerCase().contains(_search.text.toLowerCase()))
        .toList();

    final selected = filtered.isEmpty
        ? null
        : filtered[_selectedIndex.clamp(0, filtered.length - 1)];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yetkilendirme'),
        actions: const [
          SizedBox(width: 12),
        ],
      ),
      body: Row(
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
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final u = filtered[index];
                      final selectedTile = index == _selectedIndex;
                      return InkWell(
                        onTap: () => setState(() => _selectedIndex = index),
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
                                child: Text(u.name.isNotEmpty
                                    ? u.name.trim().split(' ').map((e) => e[0]).take(2).join()
                                    : '?'),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(u.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text(u.email,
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
                                  color: _roleChipColor(context, u.role),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(roleLabel(u.role),
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.white)),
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
                      onPressed: _onAddUser,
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
                : _UserDetailPaneT(
              key: ValueKey(selected.id),
              user: selected,
              onChanged: (updated) {
                final idx = _users.indexWhere((e) => e.id == updated.id);
                if (idx != -1) setState(() => _users[idx] = updated);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Değişiklikler kaydedildi.')),
                );
              },
            ),
          )
        ],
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
      case Role.customer:
        return Colors.grey;
    }
  }

  void _onAddUser() {
    setState(() {
      _users.add(AppUserT(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Yeni Kullanıcı',
        email: 'yeni@firma.com',
        role: Role.technician,
        active: true,
      ));
      _selectedIndex = _users.length - 1;
    });
  }
}

class _UserDetailPaneT extends StatefulWidget {
  final AppUserT user;
  final ValueChanged<AppUserT> onChanged;
  const _UserDetailPaneT({super.key, required this.user, required this.onChanged});

  @override
  State<_UserDetailPaneT> createState() => _UserDetailPaneTState();
}

class _UserDetailPaneTState extends State<_UserDetailPaneT> {
  late AppUserT _editing;

  @override
  void initState() {
    super.initState();
    _editing = AppUserT(
      id: widget.user.id,
      name: widget.user.name,
      email: widget.user.email,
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
  }

  @override
  Widget build(BuildContext context) {
    final eff = effectivePerms(_editing);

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
                  decoration: const InputDecoration(labelText: 'Ad Soyad'),
                  onChanged: (v) => _editing.name = v,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: _editing.email),
                  decoration: const InputDecoration(labelText: 'E-posta'),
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
                    // rol değişince override'ları temizlemek opsiyonel
                    // _editing.overrides = null;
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

          _PermissionMatrixT(
            effective: eff,
            onToggle: (module, perm, value) {
              setState(() {
                _editing.overrides ??= effectivePerms(_editing);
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
                    _editing = AppUserT(
                      id: widget.user.id,
                      name: widget.user.name,
                      email: widget.user.email,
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
          Text('Örnek Erişim Kontrolü',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _GateDemoButtonT(
                label: 'Teklifler sayfasını görüntüle',
                module: Module.offers,
                perm: Perm.view,
                user: _editing,
              ),
              _GateDemoButtonT(
                label: 'Görev oluştur',
                module: Module.tasks,
                perm: Perm.create,
                user: _editing,
              ),
              _GateDemoButtonT(
                label: 'Kullanıcıyı sil',
                module: Module.userAdmin,
                perm: Perm.delete,
                user: _editing,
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

class _PermissionMatrixT extends StatelessWidget {
  final Map<Module, Set<Perm>> effective;
  final void Function(Module module, Perm perm, bool value) onToggle;

  const _PermissionMatrixT({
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

class _GateDemoButtonT extends StatelessWidget {
  final String label;
  final Module module;
  final Perm perm;
  final AppUserT user;

  const _GateDemoButtonT({
    required this.label,
    required this.module,
    required this.perm,
    required this.user,
  });

  bool _allowed() {
    final eff = effectivePerms(user);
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
}*/
