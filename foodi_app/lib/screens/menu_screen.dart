import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen(this.restaurant, {super.key});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final api = AppScope.of(context).api;
    return Scaffold(
      appBar: AppBar(title: Text(restaurant.name)),
      body: Loader<List<MenuItem>>(
        load: () => api.menu(restaurant.id),
        builder: (context, items, _) {
          final groups = <String, List<MenuItem>>{};
          for (final item in items) {
            groups.putIfAbsent(item.categoryName, () => []).add(item);
          }
          return ListView(
            padding: const EdgeInsets.all(24),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              if (restaurant.description.isNotEmpty) Text(restaurant.description),
              if (items.isEmpty) const Message('Aucun plat au menu.'),
              for (final group in groups.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 24, bottom: 12),
                  child: Text(group.key,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ),
                for (final item in group.value) DishTile(item),
              ],
            ],
          );
        },
      ),
    );
  }
}

class DishTile extends StatelessWidget {
  const DishTile(this.item, {super.key, this.showRestaurant = false});

  final MenuItem item;
  final bool showRestaurant;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(children: [
          ApiImage(item.imageUrl, width: 96, height: 96),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              if (showRestaurant)
                Text(item.restaurantName, style: const TextStyle(color: AppColors.muted)),
              if (item.description.isNotEmpty)
                Text(item.description, maxLines: 2, overflow: TextOverflow.ellipsis),
              Text(money(item.price), style: const TextStyle(color: AppColors.primary)),
            ]),
          ),
          item.available
              ? IconButton.filled(
                  tooltip: 'Ajouter au panier',
                  icon: const Icon(Icons.add),
                  onPressed: () => addToCart(context, item.id),
                )
              : const Text('Indisponible'),
        ]),
      );
}

/// Un panier ne contient qu'un restaurant : on propose de le remplacer.
Future<void> addToCart(BuildContext context, int menuItemId) async {
  final state = AppScope.read(context);
  try {
    try {
      state.setCart(await state.api.addToCart(menuItemId, 1));
    } on ApiException catch (e) {
      if (e.code != 'CART_RESTAURANT_CONFLICT' || !context.mounted) rethrow;
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Remplacer le panier ?'),
          content: Text(e.message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Non')),
            TextButton(
                onPressed: () => Navigator.pop(dialog, true), child: const Text('Remplacer')),
          ],
        ),
      );
      if (replace != true) return;
      await state.api.clearCart();
      state.setCart(await state.api.addToCart(menuItemId, 1));
    }
    if (context.mounted) toast(context, 'Ajouté au panier');
  } catch (e) {
    if (context.mounted) toast(context, e);
  }
}
