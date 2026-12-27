import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'restaurants_screen.dart';
import 'search_screen.dart';

/// Barre du bas de la maquette : Accueil, Rechercher, Panier, Profil.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final count = AppScope.of(context).cart.itemCount;
    const pages = [RestaurantsScreen(), SearchScreen(), CartScreen(), ProfileScreen()];
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
          if (i == 2) AppScope.read(context).refreshCart().ignore();
        },
        destinations: [
          const NavigationDestination(
              icon: FigmaAsset('nav_accueil', icon: Icons.home_outlined), label: 'Accueil'),
          const NavigationDestination(
              icon: FigmaAsset('nav_rechercher', icon: Icons.search), label: 'Rechercher'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const FigmaAsset('nav_panier', icon: Icons.shopping_cart_outlined),
            ),
            label: 'Panier',
          ),
          const NavigationDestination(
              icon: FigmaAsset('nav_profil', icon: Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
