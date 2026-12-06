import 'dart:io';

import 'package:flutter/material.dart';

import 'local_auth_service.dart';

Future<bool> showChangePasswordDialog(
  BuildContext context, {
  required LocalAuthService auth,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (_) => _ChangePasswordDialog(auth: auth),
      ) ??
      false;
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({required this.auth});

  final LocalAuthService auth;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _busy = false;
  bool _showPasswords = false;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final error = await widget.auth.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (!mounted) return;
      if (error != null) {
        setState(() => _error = error);
        return;
      }
      Navigator.of(context).pop(true);
    } on SocketException {
      if (mounted) {
        setState(() => _error = 'Backend tidak terhubung. Coba lagi.');
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Kata sandi gagal diperbarui. Coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah kata sandi'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Masukkan kata sandi saat ini, lalu buat kata sandi baru minimal 8 karakter. Setelah berhasil, kamu akan diminta masuk lagi.',
                style: TextStyle(height: 1.4),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('current-password'),
                controller: _currentController,
                obscureText: !_showPasswords,
                decoration: const InputDecoration(
                  labelText: 'Kata sandi saat ini',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Masukkan kata sandi saat ini.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('new-password'),
                controller: _newController,
                obscureText: !_showPasswords,
                decoration: const InputDecoration(
                  labelText: 'Kata sandi baru',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.length < 8) {
                    return 'Gunakan minimal 8 karakter.';
                  }
                  if (value == _currentController.text) {
                    return 'Kata sandi baru harus berbeda.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('confirm-new-password'),
                controller: _confirmController,
                obscureText: !_showPasswords,
                decoration: const InputDecoration(
                  labelText: 'Ulangi kata sandi baru',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value != _newController.text
                    ? 'Konfirmasi belum sama.'
                    : null,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(
                    () => _showPasswords = !_showPasswords,
                  ),
                  icon: Icon(
                    _showPasswords ? Icons.visibility_off : Icons.visibility,
                  ),
                  label: Text(_showPasswords ? 'Sembunyikan' : 'Tampilkan'),
                ),
              ),
              if (_error != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFF9D302B)),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
