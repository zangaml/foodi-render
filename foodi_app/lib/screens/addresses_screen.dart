import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key, this.selecting = false});

  final bool selecting;

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  final _input = TextEditingController();
  List<String> _addresses = [];

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    state.store.addresses(state.user!.id).then((value) {
      if (mounted) setState(() => _addresses = value);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save(List<String> value) async {
    final state = AppScope.read(context);
    setState(() => _addresses = value);
    await state.store.saveAddresses(state.user!.id, value);
  }

  Future<void> _add() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    await _save([text, ..._addresses.where((a) => a != text)]);
    if (mounted && widget.selecting) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Adresses')),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          TextField(
            controller: _input,
            maxLength: 500,
            decoration: const InputDecoration(labelText: 'Quartier, rue, repère'),
            onSubmitted: (_) => _add(),
          ),
          FilledButton(onPressed: _add, child: const Text('Ajouter')),
          const SizedBox(height: 16),
          if (_addresses.isEmpty) const Message('Aucune adresse enregistrée.'),
          for (final address in _addresses)
            ListTile(
              leading: const FigmaAsset('icon_adresse', icon: Icons.location_on),
              title: Text(address),
              onTap: widget.selecting ? () => Navigator.pop(context, address) : null,
              trailing: IconButton(
                tooltip: 'Supprimer',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _save(_addresses.where((a) => a != address).toList()),
              ),
            ),
        ]),
      );
}
