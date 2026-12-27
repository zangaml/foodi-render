import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'server_dialog.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;

  @override
  void dispose() {
    for (final c in [_identifier, _name, _phone, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) => (v?.trim().isEmpty ?? true) ? 'Champ obligatoire' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final state = AppScope.read(context);
    if (_register) {
      await state.register(
          _name.text.trim(), _phone.text.trim(), _email.text.trim(), _password.text);
    } else {
      await state.login(_identifier.text.trim(), _password.text);
    }
  }

  Widget _field(TextEditingController c, String label,
          {TextInputType? type, bool secret = false, String? Function(String?)? validator}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: ValueKey(label),
          controller: c,
          keyboardType: type,
          obscureText: secret,
          decoration: InputDecoration(labelText: label),
          validator: validator ?? _required,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(actions: [
        IconButton(
          tooltip: 'Adresse du serveur',
          icon: const Icon(Icons.dns_outlined),
          onPressed: () => showServerDialog(context),
        ),
      ]),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const Center(child: FigmaAsset('logo', icon: Icons.fastfood, size: 112)),
          const SizedBox(height: 8),
          const Text('FOODI',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.primary)),
          const SizedBox(height: 32),
          if (state.sessionExpired)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text('Votre session a expiré, reconnectez-vous.',
                  style: TextStyle(color: AppColors.danger)),
            ),
          if (_register) ...[
            _field(_name, 'Nom complet'),
            _field(_phone, 'Téléphone', type: TextInputType.phone),
            _field(_email, 'Email', type: TextInputType.emailAddress),
          ] else
            _field(_identifier, 'Téléphone ou email'),
          _field(_password, 'Mot de passe',
              secret: true,
              validator: _register
                  ? (v) => (v?.length ?? 0) < 8 ? '8 caractères minimum' : null
                  : null),
          const SizedBox(height: 12),
          SubmitButton(_register ? 'Créer mon compte' : 'Se connecter', _submit),
          TextButton(
            onPressed: () => setState(() => _register = !_register),
            child: Text(_register ? 'J\'ai déjà un compte' : 'Créer un compte'),
          ),
          if (!_register)
            TextButton(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const ResetScreen())),
              child: const Text('Mot de passe oublié ?'),
            ),
        ]),
      ),
    );
  }
}

class ResetScreen extends StatefulWidget {
  const ResetScreen({super.key});

  @override
  State<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends State<ResetScreen> {
  final _identifier = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _identifier.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = AppScope.of(context).api;
    return Scaffold(
      appBar: AppBar(title: const Text('Mot de passe')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        TextField(
            controller: _identifier,
            decoration: const InputDecoration(labelText: 'Téléphone ou email')),
        const SizedBox(height: 12),
        if (_sent) ...[
          TextField(
              controller: _code, decoration: const InputDecoration(labelText: 'Code reçu')),
          const SizedBox(height: 12),
          TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Nouveau mot de passe')),
          const SizedBox(height: 24),
          SubmitButton('Changer le mot de passe', () async {
            await api.resetPassword(_identifier.text.trim(), _code.text.trim(), _password.text);
            if (!context.mounted) return;
            toast(context, 'Mot de passe modifié.');
            Navigator.of(context).pop();
          }),
        ] else
          SubmitButton('Recevoir un code', () async {
            await api.forgotPassword(_identifier.text.trim());
            if (mounted) setState(() => _sent = true);
          }),
      ]),
    );
  }
}
