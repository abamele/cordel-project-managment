// auth_service.dart
import 'package:cordelprojectmanagement/screens/tests/permission-gate.dart';
import 'package:cordelprojectmanagement/screens/tests/test2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthService with ChangeNotifier {
  AppUserT? _currentUser;

  AppUserT? get currentUser => _currentUser;

  void login(AppUserT user) {
    _currentUser = user;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  bool hasPermission(Module module, Perm perm) {
    if (_currentUser == null) return false;
    if (!_currentUser!.active) return false;

    final eff = effectivePerms(_currentUser!);
    return (eff[module] ?? {}).contains(perm);
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ana Sayfa'),
        actions: [
          if (authService.currentUser != null)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => authService.logout(),
            ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (authService.currentUser == null)
              ElevatedButton(
                onPressed: () {
                  // Demo login - gerçek uygulamada proper auth yapılmalı
                  final demoUser = AppUserT(
                    id: '1',
                    name: 'Demo Yönetici',
                    email: 'demo@firma.com',
                    role: Role.manager,
                    active: true,
                  );
                  authService.login(demoUser);
                },
                child: const Text('Demo Giriş Yap'),
              )
            else
              Column(
                children: [
                  Text('Hoş geldiniz, ${authService.currentUser!.name}'),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildNavButton(context, 'Projeler', Module.projects, Perm.view, '/projects'),
                      _buildNavButton(context, 'Görevler', Module.tasks, Perm.view, '/tasks'),
                      _buildNavButton(context, 'Teklifler', Module.offers, Perm.view, '/offers'),
                      _buildNavButton(context, 'Raporlar', Module.reports, Perm.view, '/reports'),
                      _buildNavButton(context, 'Kullanıcı Yönetimi', Module.userAdmin, Perm.view, '/user-admin'),
                      _buildNavButton(context, 'Yetkilendirme', Module.userAdmin, Perm.view, '/auth'),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavButton(BuildContext context, String text, Module module, Perm perm, String route) {
    final authService = Provider.of<AuthService>(context);

    return PermissionGate(
      user: authService.currentUser,
      module: module,
      perm: perm,
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, route),
        child: Text(text),
      ),
      deniedChild: ElevatedButton(
        onPressed: null,
        child: Text(text),
      ),
    );
  }
}