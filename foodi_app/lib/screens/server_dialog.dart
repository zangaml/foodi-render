import 'package:flutter/material.dart';

import '../state/app_state.dart';

/// Changer l'adresse de l'API sans recompiler (utile sur un vrai téléphone).
Future<void> showServerDialog(BuildContext context) async {
  final state = AppScope.read(context);
  var value = state.client.baseUrl;
  final result = await showDialog<String>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Adresse de l\'API'),
      content: TextFormField(
        initialValue: value,
        keyboardType: TextInputType.url,
        onChanged: (v) => value = v,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Annuler')),
        TextButton(
            onPressed: () => Navigator.pop(dialog, value), child: const Text('Enregistrer')),
      ],
    ),
  );
  if (result != null && result.startsWith('http')) await state.setBaseUrl(result);
}
