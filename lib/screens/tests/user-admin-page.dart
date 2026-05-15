// user_admin_page.dart
import 'package:cordelprojectmanagement/screens/tests/permission-gate.dart';
import 'package:cordelprojectmanagement/screens/tests/test2.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'authServ.dart';

class UserAdminPage extends StatelessWidget {
  const UserAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kullanıcı Yönetimi'),
      ),
      body: PermissionGate(
        user: authService.currentUser,
        module: Module.userAdmin,
        perm: Perm.view,
        child: const UserAdminContent(),
        deniedChild: const Center(
          child: Text('Kullanıcı yönetimine erişim yetkiniz bulunmamaktadır'),
        ),
      ),
    );
  }
}

class UserAdminContent extends StatelessWidget {
  const UserAdminContent({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final demoUsers = [
      AppUserT(id: '1', name: 'Ahmet Yıldız', email: 'ahmet@firma.com', role: Role.technician, active: true),
      AppUserT(id: '2', name: 'Mehmet Kaya', email: 'mehmet@firma.com', role: Role.customer, active: false),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Text('Kullanıcı Listesi', style: TextStyle(fontSize: 20)),
              const Spacer(),
              PermissionGate(
                user: authService.currentUser,
                module: Module.userAdmin,
                perm: Perm.create,
                child: ElevatedButton.icon(
                  onPressed: () => _createUser(context),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Yeni Kullanıcı'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: demoUsers.length,
            itemBuilder: (context, index) => UserListItem(user: demoUsers[index]),
          ),
        ),
      ],
    );
  }

  void _createUser(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateUserPage()),
    );
  }
}

class UserListItem extends StatelessWidget {
  final AppUserT user;

  const UserListItem({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return ListTile(
      leading: CircleAvatar(child: Text(user.name[0])),
      title: Text(user.name),
      subtitle: Text('${user.email} - ${roleLabel(user.role)}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PermissionGate(
            user: authService.currentUser,
            module: Module.userAdmin,
            perm: Perm.edit,
            child: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _editUser(context, user),
            ),
          ),
          PermissionGate(
            user: authService.currentUser,
            module: Module.userAdmin,
            perm: Perm.delete,
            child: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteUser(context, user),
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  void _editUser(BuildContext context, AppUserT user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditUserPage(user: user),
      ),
    );
  }

  void _deleteUser(BuildContext context, AppUserT user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text('${user.name} kullanıcısı silinecek. Emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${user.name} silindi')),
              );
            },
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class CreateUserPage extends StatelessWidget {
  const CreateUserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Kullanıcı')),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('Yeni kullanıcı oluşturma formu burada yer alacak'),
      ),
    );
  }
}

class EditUserPage extends StatelessWidget {
  final AppUserT user;

  const EditUserPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${user.name} Düzenle')),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('Kullanıcı düzenleme formu burada yer alacak'),
      ),
    );
  }
}