import 'package:flutter/material.dart';

import 'api_service.dart';
import 'theme.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  Map<String, dynamic>? _user;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _user = await ApiService.instance.currentUser();
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editProfile() async {
    final firstName = TextEditingController(
      text: _user?['first_name']?.toString() ?? '',
    );
    final lastName = TextEditingController(
      text: _user?['last_name']?.toString() ?? '',
    );
    final phone = TextEditingController(
      text: _user?['phone']?.toString() ?? '',
    );
    final values = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: firstName,
              decoration: const InputDecoration(labelText: 'First name'),
            ),
            TextField(
              controller: lastName,
              decoration: const InputDecoration(labelText: 'Last name'),
            ),
            TextField(
              controller: phone,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, {
              'first_name': firstName.text,
              'last_name': lastName.text,
              'phone': phone.text,
            }),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    firstName.dispose();
    lastName.dispose();
    phone.dispose();
    if (values == null) return;
    try {
      await ApiService.instance.updateUser(values);
      await _load();
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _logout() async {
    await ApiService.instance.logout();
    if (mounted)
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          backgroundColor: AppColors.primary,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!),
                        TextButton(
                            onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        const CircleAvatar(
                          radius: 48,
                          child: Icon(Icons.person, size: 48),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            '${_user?['first_name'] ?? ''} ${_user?['last_name'] ?? ''}'
                                .trim(),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        Center(child: Text(_user?['email']?.toString() ?? '')),
                        const SizedBox(height: 24),
                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                title: const Text('Phone'),
                                subtitle: Text(
                                  (_user?['phone']?.toString().isNotEmpty ??
                                          false)
                                      ? _user!['phone'].toString()
                                      : 'Not set',
                                ),
                              ),
                              ListTile(
                                title: const Text('Account type'),
                                subtitle: Text(
                                    _user?['role']?.toString() ?? 'Client'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _editProfile,
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit profile'),
                        ),
                        TextButton.icon(
                          onPressed: _logout,
                          icon: const Icon(Icons.logout),
                          label: const Text('Log out'),
                        ),
                      ],
                    ),
                  ),
      );
}
