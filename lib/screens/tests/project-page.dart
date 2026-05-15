// projects_page.dart
import 'package:cordelprojectmanagement/screens/tests/permission-gate.dart';
import 'package:cordelprojectmanagement/screens/tests/test2.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'authServ.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projeler'),
      ),
      body: PermissionGate(
        user: authService.currentUser,
        module: Module.projects,
        perm: Perm.view,
        child: const ProjectsContent(),
        deniedChild: const Center(
          child: Text('Projeleri görüntüleme yetkiniz bulunmamaktadır'),
        ),
      ),
    );
  }
}

class ProjectsContent extends StatelessWidget {
  const ProjectsContent({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Text('Proje Listesi', style: TextStyle(fontSize: 20)),
              const Spacer(),
              PermissionGate(
                user: authService.currentUser,
                module: Module.projects,
                perm: Perm.create,
                child: ElevatedButton.icon(
                  onPressed: () => _createProject(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Yeni Proje'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) => ProjectListItem(index: index),
          ),
        ),
      ],
    );
  }

  void _createProject(BuildContext context) {
    // Yeni proje oluşturma işlemi
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Yeni proje oluşturuluyor...')),
    );
  }
}

class ProjectListItem extends StatelessWidget {
  final int index;

  const ProjectListItem({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return ListTile(
      title: Text('Proje ${index + 1}'),
      subtitle: Text('Açıklama ${index + 1}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PermissionGate(
            user: authService.currentUser,
            module: Module.projects,
            perm: Perm.edit,
            child: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _editProject(context, index),
            ),
          ),
          PermissionGate(
            user: authService.currentUser,
            module: Module.projects,
            perm: Perm.delete,
            child: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteProject(context, index),
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  void _editProject(BuildContext context, int index) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Proje $index düzenleniyor...')),
    );
  }

  void _deleteProject(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text('Proje $index silinecek. Emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Proje $index silindi')),
              );
            },
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}