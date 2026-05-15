import 'dart:math';
import 'package:cordelprojectmanagement/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/role.dart';
import '../models/users.dart';
import '../providers/user-role-provider.dart';

class AddUserDialog extends StatefulWidget {
  final Function(Users) onUserAdded;

  const AddUserDialog({super.key, required this.onUserAdded});

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  Role _selectedRole = Role.technician;
  bool _isActive = true;
  bool _isLoading = false;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _generateAndSetPassword(); // Auto-generate password on init
  }

  String _generatePassword() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final randomPart = String.fromCharCodes(Iterable.generate(
      4,
          (_) => chars.codeUnitAt(_random.nextInt(chars.length)),
    ));
    return 'Cordel$randomPart';
  }

  void _generateAndSetPassword() {
    final newPassword = _generatePassword();
    setState(() {
      _passwordController.text = newPassword;
      _confirmPasswordController.text = newPassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Responsive(
      mobile: AlertDialog(
        title: Center(child: const Text('Kullanıcı Ekle')),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /*if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ),*/
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Ad Soyad",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  width: MediaQuery.of(context).size.width,
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'Ad Soyad *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Lütfen ad soyad giriniz';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("E-Posta",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      hintText: 'E-posta *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Lütfen e-posta adresi giriniz';
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return 'Geçerli bir e-posta adresi giriniz';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Parola",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: TextFormField(
                    controller: _passwordController,
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: 'Parola *',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.autorenew),
                        onPressed: _isLoading ? null : _generateAndSetPassword,
                        tooltip: 'Yeni Parola Oluştur',
                      ),
                    ),
                    //obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Lütfen parola giriniz';
                      }
                      if (value.length < 6) {
                        return 'Parola en az 6 karakter olmalıdır';
                      }
                      return null;
                    },
                  ),
                ),
                /*SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Parola Tekrar",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration: const InputDecoration(
                    hintText: 'Parola Tekrar *',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Lütfen parolayı tekrar giriniz';
                    }
                    if (value != _passwordController.text) {
                      return 'Parolalar eşleşmiyor';
                    }
                    return null;
                  },
                ),*/
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Rol",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: DropdownButtonFormField<Role>(
                    value: _selectedRole,
                    decoration: const InputDecoration(
                      hintText: 'Rol *',
                      border: OutlineInputBorder(),
                    ),
                    items: Role.values.map((Role role) {
                      return DropdownMenuItem<Role>(
                        value: role,
                        child: Text(roleLabel(role)),
                      );
                    }).toList(),
                    onChanged: (Role? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedRole = newValue;
                        });
                      }
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Lütfen bir rol seçiniz';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Durum",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Checkbox(
                      value: _isActive,
                      onChanged: _isLoading
                          ? null
                          : (bool? value) {
                        setState(() {
                          _isActive = value ?? true;
                        });
                      },
                    ),
                    const Text('Aktif Kullanıcı'),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : _submitForm,
            child: _isLoading
                ? const CircularProgressIndicator()
                : const Text('Oluştur'),
          ),
        ],
      ),
      tablet: AlertDialog(
        title: Center(child: const Text('Kullanıcı Ekle')),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /*if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ),*/
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Ad Soyad",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  width: MediaQuery.of(context).size.width * 0.4,
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'Ad Soyad *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Lütfen ad soyad giriniz';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("E-Posta",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      hintText: 'E-posta *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Lütfen e-posta adresi giriniz';
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return 'Geçerli bir e-posta adresi giriniz';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Parola",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: TextFormField(
                    controller: _passwordController,
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: 'Parola *',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.autorenew),
                        onPressed: _isLoading ? null : _generateAndSetPassword,
                        tooltip: 'Yeni Parola Oluştur',
                      ),
                    ),
                    //obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Lütfen parola giriniz';
                      }
                      if (value.length < 6) {
                        return 'Parola en az 6 karakter olmalıdır';
                      }
                      return null;
                    },
                  ),
                ),
                /*SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Parola Tekrar",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration: const InputDecoration(
                    hintText: 'Parola Tekrar *',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Lütfen parolayı tekrar giriniz';
                    }
                    if (value != _passwordController.text) {
                      return 'Parolalar eşleşmiyor';
                    }
                    return null;
                  },
                ),*/
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Rol",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: DropdownButtonFormField<Role>(
                    value: _selectedRole,
                    decoration: const InputDecoration(
                      hintText: 'Rol *',
                      border: OutlineInputBorder(),
                    ),
                    items: Role.values.map((Role role) {
                      return DropdownMenuItem<Role>(
                        value: role,
                        child: Text(roleLabel(role)),
                      );
                    }).toList(),
                    onChanged: (Role? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedRole = newValue;
                        });
                      }
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Lütfen bir rol seçiniz';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Durum",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Checkbox(
                      value: _isActive,
                      onChanged: _isLoading
                          ? null
                          : (bool? value) {
                        setState(() {
                          _isActive = value ?? true;
                        });
                      },
                    ),
                    const Text('Aktif Kullanıcı'),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : _submitForm,
            child: _isLoading
                ? const CircularProgressIndicator()
                : const Text('Oluştur'),
          ),
        ],
      ),
      desktop: AlertDialog(
        title: Center(child: const Text('Kullanıcı Ekle')),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /*if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ),*/
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Ad Soyad",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  width: MediaQuery.of(context).size.width * 0.5,
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'Ad Soyad *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Lütfen ad soyad giriniz';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("E-Posta",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      hintText: 'E-posta *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Lütfen e-posta adresi giriniz';
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return 'Geçerli bir e-posta adresi giriniz';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Parola",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: TextFormField(
                    controller: _passwordController,
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: 'Parola *',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.autorenew),
                        onPressed: _isLoading ? null : _generateAndSetPassword,
                        tooltip: 'Yeni Parola Oluştur',
                      ),
                    ),
                    //obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Lütfen parola giriniz';
                      }
                      if (value.length < 6) {
                        return 'Parola en az 6 karakter olmalıdır';
                      }
                      return null;
                    },
                  ),
                ),
                /*SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Parola Tekrar",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration: const InputDecoration(
                    hintText: 'Parola Tekrar *',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Lütfen parolayı tekrar giriniz';
                    }
                    if (value != _passwordController.text) {
                      return 'Parolalar eşleşmiyor';
                    }
                    return null;
                  },
                ),*/
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Rol",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.0, right: 8.0),
                  child: DropdownButtonFormField<Role>(
                    value: _selectedRole,
                    decoration: const InputDecoration(
                      hintText: 'Rol *',
                      border: OutlineInputBorder(),
                    ),
                    items: Role.values.map((Role role) {
                      return DropdownMenuItem<Role>(
                        value: role,
                        child: Text(roleLabel(role)),
                      );
                    }).toList(),
                    onChanged: (Role? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedRole = newValue;
                        });
                      }
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Lütfen bir rol seçiniz';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  margin: EdgeInsets.only(left: 8.0),
                  child: Row(
                    children: [
                      Text("Durum",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      Text("*",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Checkbox(
                      value: _isActive,
                      onChanged: _isLoading
                          ? null
                          : (bool? value) {
                        setState(() {
                          _isActive = value ?? true;
                        });
                      },
                    ),
                    const Text('Aktif Kullanıcı'),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : _submitForm,
            child: _isLoading
                ? const CircularProgressIndicator()
                : const Text('Oluştur'),
          ),
        ],
      ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final newUser = Users(
          name: _nameController.text.trim() ?? '',
          email: _emailController.text.trim() ?? '',
          password: _passwordController.text.trim() ?? '',
          role: _selectedRole,
          active: _isActive,
        );

        // Get the provider and ensure role templates are loaded
        final userProvider = Provider.of<UserRoleProvider>(context, listen: false);

        // Use the public method to ensure templates are loaded
        await userProvider.ensureRoleTemplatesLoaded();

        await widget.onUserAdded(newUser);

      } catch (e) {
        setState(() => _isLoading = false);
        rethrow;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}