import 'package:flutter/material.dart';

import '../config.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';

/// Maquette « Page 6 » : Mon panier.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _busy = false;

  Future<void> _change(Future<Cart> Function() call) async {
    if (_busy) return;
    setState(() => _busy = true);
    final state = AppScope.read(context);
    try {
      state.setCart(await call());
    } catch (e) {
      if (mounted) toast(context, e);
      state.refreshCart().ignore();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cart = state.cart;
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier'), actions: const [
        Padding(
          padding: EdgeInsets.only(right: 24),
          child: FigmaAsset('icon_panier', icon: Icons.shopping_cart, size: 34),
        ),
      ]),
      body: RefreshIndicator(
        onRefresh: () async {
          try {
            await state.refreshCart();
          } catch (e) {
            if (context.mounted) toast(context, e);
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(24),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (cart.items.isEmpty) const Message('Votre panier est vide.'),
            for (final line in cart.items) _line(state, line),
            if (cart.items.isNotEmpty) ...[
              const Divider(height: 32),
              amountRow('Sous-total', cart.total),
              amountRow('Livraison', kDeliveryFee),
              const SizedBox(height: 16),
              amountRow('Total', cart.total + kDeliveryFee, strong: true),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy || cart.items.any((i) => !i.available)
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const CheckoutScreen())),
                child: const Text('Valider la commande'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _line(AppState state, CartLine line) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(children: [
          ApiImage(line.imageUrl, width: 120, height: 130),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(line.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(money(line.unitPrice), style: const TextStyle(fontSize: 17)),
              if (!line.available)
                const Text('Indisponible', style: TextStyle(color: AppColors.danger)),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                IconButton(
                  tooltip: line.quantity > 1 ? 'Diminuer' : 'Retirer',
                  icon: Icon(line.quantity > 1
                      ? Icons.remove_circle_outline
                      : Icons.delete_outline),
                  onPressed: _busy
                      ? null
                      : () => _change(() => line.quantity > 1
                          ? state.api.setQuantity(line.id, line.quantity - 1)
                          : state.api.removeLine(line.id)),
                ),
                Text('${line.quantity}', style: const TextStyle(fontSize: 18)),
                IconButton(
                  tooltip: 'Augmenter',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _busy || line.quantity >= 50 || !line.available
                      ? null
                      : () =>
                          _change(() => state.api.setQuantity(line.id, line.quantity + 1)),
                ),
              ]),
            ]),
          ),
        ]),
      );
}

Widget amountRow(String label, int value, {bool strong = false}) {
  final style = TextStyle(
      fontSize: strong ? 24 : 18, fontWeight: strong ? FontWeight.w800 : FontWeight.w400);
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: style),
      Text(money(value), style: style),
    ]),
  );
}
