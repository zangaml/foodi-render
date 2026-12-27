import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'tracking_screen.dart';

/// Maquette « Page 9 » : Toutes / En cours / Terminées.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mes commandes'),
          bottom: const TabBar(
              tabs: [Tab(text: 'Toutes'), Tab(text: 'En cours'), Tab(text: 'Terminées')]),
        ),
        body: Loader<List<Order>>(
          refreshOn: state.orderEvents,
          load: () => state.api.orders(),
          builder: (context, orders, _) => TabBarView(children: [
            _list(context, orders),
            _list(context, orders.where((o) => !o.isDone).toList()),
            _list(context, orders.where((o) => o.isDone).toList()),
          ]),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<Order> orders) => ListView(
        padding: const EdgeInsets.all(24),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (orders.isEmpty) const Message('Aucune commande.'),
          for (final order in orders)
            Card(
              margin: const EdgeInsets.only(bottom: 20),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  _Photo(order.restaurantId),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${orderCode(order.id)}\n${money(order.totalAmount)}',
                          style:
                              const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Text(statusLabel(order.status),
                          style: TextStyle(
                              color: order.isDone ? AppColors.muted : AppColors.primary)),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => TrackingScreen(order.id))),
                          child: const Text('Voir plus'),
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
        ],
      );
}

/// La commande n'a pas d'image : on reprend celle du restaurant.
class _Photo extends StatefulWidget {
  const _Photo(this.restaurantId);

  final int restaurantId;

  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> {
  late final Future<Restaurant> _restaurant =
      AppScope.read(context).api.restaurant(widget.restaurantId);

  @override
  Widget build(BuildContext context) => FutureBuilder<Restaurant>(
        future: _restaurant,
        builder: (_, snapshot) =>
            ApiImage(snapshot.data?.imageUrl, width: 110, height: 130),
      );
}
