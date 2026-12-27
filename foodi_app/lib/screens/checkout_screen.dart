import 'dart:math';

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../config.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'addresses_screen.dart';
import 'cart_screen.dart';
import 'payment_screen.dart';
import 'tracking_screen.dart';

String _newKey() {
  final random = Random.secure();
  return List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

/// Maquette « Page 7 » : adresse de livraison et mode de paiement.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  String? _address;
  String _method = 'CASH_ON_DELIVERY';
  bool _pickup = false;
  List<PaymentOption> _options = [];

  // Réutilisés tant que le sort de la commande est inconnu : pas de doublon.
  String? _key;
  Json? _pending;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    _phone.text = state.user!.phone;
    final saved = await state.store.addresses(state.user!.id);
    if (mounted && saved.isNotEmpty) setState(() => _address ??= saved.first);
    try {
      final options = await state.api.paymentMethods();
      if (mounted) setState(() => _options = options);
    } catch (e) {
      if (mounted) toast(context, e);
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  bool _available(String method) =>
      method == 'CASH_ON_DELIVERY' || _options.any((o) => o.method == method && o.available);

  Future<void> _chooseAddress() async {
    final chosen = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const AddressesScreen(selecting: true)));
    if (mounted && chosen != null) setState(() => _address = chosen);
  }

  Future<void> _confirm() async {
    final state = AppScope.read(context);
    if (_pending == null && !_pickup && _address == null) {
      toast(context, 'Choisissez une adresse de livraison.');
      return;
    }
    final body = _pending ??
        <String, dynamic>{
          'deliveryMode': _pickup ? 'PICKUP' : 'DELIVERY',
          if (!_pickup) 'deliveryAddress': _address,
          'deliveryPhone': _phone.text.trim(),
          if (_notes.text.trim().isNotEmpty) 'notes': _notes.text.trim(),
          'paymentMethod': _method,
          'expectedTotal': state.cart.total + (_pickup ? 0 : kDeliveryFee),
        };
    _key ??= _newKey();
    Order order;
    try {
      order = await state.api.checkout(body, _key!);
    } on ApiException catch (e) {
      if (e.isUncertain) {
        _pending = body;
        throw ApiException(e.code,
            '${e.message}\nRéessayez : la même commande sera renvoyée, sans doublon.');
      }
      _pending = null;
      _key = null;
      if (e.code != 'PRICE_CHANGED' || !mounted) rethrow;
      final accept = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Le prix a changé'),
          content: Text(e.message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Annuler')),
            TextButton(
                onPressed: () => Navigator.pop(dialog, true), child: const Text('Commander')),
          ],
        ),
      );
      await state.refreshCart();
      if (accept != true) return;
      body.remove('expectedTotal');
      _key = _newKey();
      _pending = body;
      order = await state.api.checkout(body, _key!);
    }
    _pending = null;
    _key = null;
    state.refreshCart().ignore();
    if (!mounted) return;
    final navigator = Navigator.of(context)..popUntil((r) => r.isFirst);
    navigator.push(MaterialPageRoute<void>(
        builder: (_) => order.needsPayment ? PaymentScreen(order.id) : TrackingScreen(order.id)));
  }

  Widget _option(String method, String label, String asset, IconData icon) {
    final enabled = _available(method);
    final selected = _method == method;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        enabled: enabled,
        selected: selected,
        minTileHeight: 80,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? AppColors.primary : AppColors.surface, width: 2),
        ),
        leading: FigmaAsset(asset, icon: icon, size: 44),
        title: Text(label, style: const TextStyle(fontSize: 18)),
        subtitle: enabled ? null : const Text('Indisponible pour le moment'),
        trailing: selected ? const Icon(Icons.check_circle) : null,
        onTap: () => setState(() => _method = method),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = AppScope.of(context).cart.total + (_pickup ? 0 : kDeliveryFee);
    return Scaffold(
      appBar: AppBar(title: const Text('Adresse de livraison')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Je viens chercher ma commande'),
          value: _pickup,
          onChanged: (v) => setState(() => _pickup = v),
        ),
        if (!_pickup)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const FigmaAsset('icon_adresse', icon: Icons.location_on, size: 52),
              title: Text(_address ?? 'Aucune adresse enregistrée'),
              subtitle: const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Choisir une autre adresse',
                    style: TextStyle(color: AppColors.primary)),
              ),
              onTap: _chooseAddress,
            ),
          ),
        const SizedBox(height: 16),
        TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Téléphone de contact')),
        const SizedBox(height: 12),
        TextField(
            controller: _notes,
            decoration: const InputDecoration(labelText: 'Note (facultatif)')),
        const SizedBox(height: 24),
        const Text('Mode de paiement',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        _option('ORANGE_MONEY', 'Orange Money', 'pay_orange', Icons.account_balance_wallet),
        _option('MOOV_MONEY', 'Moov Money', 'pay_moov', Icons.account_balance_wallet),
        // Présent dans la maquette, mais l'API ne propose pas Wave.
        const ListTile(
          enabled: false,
          minTileHeight: 80,
          leading: FigmaAsset('pay_wave', icon: Icons.waves, size: 44),
          title: Text('Wave', style: TextStyle(fontSize: 18)),
          subtitle: Text('Bientôt disponible'),
        ),
        const SizedBox(height: 16),
        _option('CASH_ON_DELIVERY', 'Espèces à la livraison', 'pay_cash', Icons.payments),
        amountRow('Total', total, strong: true),
        const SizedBox(height: 16),
        SubmitButton('Confirmer la commande', _confirm),
      ]),
    );
  }
}
