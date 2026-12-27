import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'menu_screen.dart';
import 'notifications_screen.dart';

/// Maquette « Page4 » : filtres en pastilles puis cartes photo + nom.
class RestaurantsScreen extends StatefulWidget {
  const RestaurantsScreen({super.key});

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  String? _type;
  List<String> _types = [];

  @override
  void initState() {
    super.initState();
    _loadTypes();
  }

  Future<void> _loadTypes() async {
    try {
      final types = await AppScope.read(context).api.restaurantTypes();
      if (mounted) setState(() => _types = types);
    } catch (_) {
      // Les filtres sont facultatifs ; la liste affiche ses propres erreurs.
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Restaurants'), actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen())),
          icon: Badge(
            isLabelVisible: state.unread > 0,
            label: Text('${state.unread}'),
            child: const Icon(Icons.notifications_none),
          ),
        ),
      ]),
      body: Column(children: [
        SizedBox(
          height: 80,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            children: [
              for (final type in <String?>[null, ..._types])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type ?? 'Tous'),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Loader<List<Restaurant>>(
            key: ValueKey(_type),
            load: () => state.api.restaurants(category: _type),
            builder: (context, list, _) => ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (list.isEmpty) const Message('Aucun restaurant pour le moment.'),
                for (final r in list) RestaurantCard(r),
                if (list.length == 20) _MoreRestaurants(_type),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class _MoreRestaurants extends StatefulWidget {
  const _MoreRestaurants(this.type);

  final String? type;

  @override
  State<_MoreRestaurants> createState() => _MoreRestaurantsState();
}

class _MoreRestaurantsState extends State<_MoreRestaurants> {
  final List<Restaurant> _extra = [];
  int _page = 0;
  bool _done = false;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final r in _extra) RestaurantCard(r),
        if (!_done)
          TextButton(
            onPressed: () async {
              try {
                final next = await AppScope.read(context)
                    .api
                    .restaurants(category: widget.type, page: _page + 1);
                if (!mounted) return;
                setState(() {
                  _page++;
                  _extra.addAll(next);
                  _done = next.length < 20;
                });
              } catch (e) {
                if (context.mounted) toast(context, e);
              }
            },
            child: const Text('Voir plus'),
          ),
      ]);
}

class RestaurantCard extends StatelessWidget {
  const RestaurantCard(this.restaurant, {super.key});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => MenuScreen(restaurant))),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ApiImage(restaurant.imageUrl, width: 128, height: 214),
            const SizedBox(width: 20),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 20),
                Text(restaurant.name.toUpperCase(),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 24),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const FigmaAsset('icon_position', icon: Icons.location_on),
                  const SizedBox(width: 8),
                  Expanded(child: Text('${restaurant.address}\n${restaurant.city}')),
                ]),
                if (restaurant.open != null) ...[
                  const SizedBox(height: 16),
                  Text(restaurant.open! ? 'Ouvert' : 'Fermé',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: restaurant.open! ? AppColors.success : AppColors.danger)),
                ],
              ]),
            ),
          ]),
        ),
      );
}
