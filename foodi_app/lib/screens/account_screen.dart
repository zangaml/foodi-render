import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';
import 'server_dialog.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final _user = AppScope.read(context).user!;
  late final _name = TextEditingController(text: _user.fullName);
  late final _email = TextEditingController(text: _user.email);
  late final _phone = TextEditingController(text: _user.phone);
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _current, _next]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(TextEditingController c, String label, {bool secret = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
            controller: c, obscureText: secret, decoration: InputDecoration(labelText: label)),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Mon compte')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        _field(_name, 'Nom complet'),
        _field(_email, 'Email'),
        _field(_phone, 'Téléphone'),
        _field(_current, 'Mot de passe actuel', secret: true),
        SubmitButton('Enregistrer', () async {
          await state.updateProfile({
            'fullName': _name.text.trim(),
            'email': _email.text.trim(),
            'phone': _phone.text.trim(),
            if (_current.text.isNotEmpty) 'currentPassword': _current.text,
          });
          if (context.mounted) toast(context, 'Profil mis à jour.');
        }),
        const SizedBox(height: 32),
        _field(_next, 'Nouveau mot de passe (8 caractères minimum)', secret: true),
        SubmitButton('Changer le mot de passe', () async {
          await state.changePassword(_current.text, _next.text);
          _next.clear();
          _current.clear();
          if (context.mounted) toast(context, 'Mot de passe modifié.');
        }),
        TextButton(
            onPressed: () => showServerDialog(context),
            child: const Text('Adresse du serveur')),
      ]),
    );
  }
}
