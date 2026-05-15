import 'package:cordelprojectmanagement/models/users.dart';

enum Role { admin, manager, technician, purchasing, accounting, internal }

enum Module {
  dashboard,
  projects,
  tasks,
  offers,
  materialStock,
  expedition,
  maintenance,
  invoices,
  reports,
  userAdmin
}

enum Perm { view, create, edit, delete }

String roleLabel(Role r) {
  switch (r) {
    case Role.admin:
      return 'Admin';
    case Role.manager:
      return 'Yönetici';
    case Role.technician:
      return 'Teknisyen';
    case Role.purchasing:
      return 'Satın Alma Sorumlusu';
    case Role.accounting:
      return 'Muhasebe';
    case Role.internal:
      return 'Stajyer';
  }
}

String moduleLabel(Module m) {
  switch (m) {
    case Module.dashboard:
      return 'Anasayfa';
    case Module.projects:
      return 'Projeler';
    case Module.tasks:
      return 'Görevler';
    case Module.offers:
      return 'Teklifler';
    case Module.materialStock:
      return 'Stok / Depo';
    case Module.expedition:
      return 'Keşif Takvimi';
    case Module.maintenance:
      return 'Montaj Ekibi / Bakım';
    case Module.invoices:
      return 'Faturalar & Ödemeler';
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
    Module.projects: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.tasks: {Perm.view},
    Module.offers: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.expedition: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.maintenance: {Perm.view},
    Module.materialStock: {Perm.view},
    Module.invoices: {Perm.view},
    Module.reports: {Perm.view},
    Module.userAdmin: {},
  },
  Role.technician: {
    Module.projects: {Perm.view},
    Module.tasks: {
      Perm.view,
      Perm.edit,
      Perm.create
    }, // kendi görevini düzenleme senaryosu
    Module.offers: {},
    Module.expedition: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.maintenance: {Perm.view},
    Module.materialStock: {},
    Module.invoices: {},
    Module.reports: {},
    Module.userAdmin: {},
  },
  Role.purchasing: {
    Module.projects: {Perm.view}, // kendi projesi filtreli varsayım
    Module.tasks: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.offers: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.expedition: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.maintenance: {},
    Module.materialStock: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.invoices: {},
    Module.reports: {Perm.view},
    Module.userAdmin: {},
  },
  Role.accounting: {
    Module.projects: {}, // kendi projesi filtreli varsayım
    Module.tasks: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.offers: {},
    Module.expedition: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.maintenance: {},
    Module.materialStock: {Perm.view},
    Module.invoices: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.reports: {Perm.view},
    Module.userAdmin: {},
  },
  Role.internal: {
    Module.projects: {Perm.view}, // kendi projesi filtreli varsayım
    Module.tasks: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.offers: {},
    Module.expedition: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.maintenance: {},
    Module.materialStock: {Perm.view, Perm.create, Perm.edit, Perm.delete},
    Module.invoices: {},
    Module.reports: {Perm.view},
    Module.userAdmin: {},
  },
};

Map<Module, Set<Perm>> effectivePerms(Users u) {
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
