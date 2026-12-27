import 'dart:async';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'menu_screen.dart';
import 'restaurants_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = AppScope.of(context).api;
    return Scaffold(
      appBar: AppBar(title: const Text('Rechercher')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search), hintText: 'Plat ou restaurant'),
            onChanged: (value) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 400), () {
                if (mounted) setState(() => _query = value.trim());
              });
            },
          ),
        ),
        Expanded(
          child: _query.length < 2
              ? const Message('Saisissez au moins 2 caractères.')
              : Loader<(List<Restaurant>, List<MenuItem>)>(
                  key: ValueKey(_query),
                  load: () async {
                    final restaurants = await api.restaurants(q: _query);
                    return (restaurants, await api.searchDishes(_query));
                  },
                  builder: (context, result, _) => ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      if (result.$1.isEmpty && result.$2.isEmpty)
                        const Message('Aucun résultat.'),
                      for (final r in result.$1) RestaurantCard(r),
                      for (final d in result.$2) DishTile(d, showRestaurant: true),
                    ],
                  ),
                ),
        ),
      ]),
    );
  }
}
